import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/aurora_motion.dart';
import '../../../../core/widgets/snackbar_service.dart';
import '../../../../services/providers/service_providers.dart';
import '../../models/photo_pair.dart';
import '../../models/project_photo.dart';
import '../../photo_paths.dart';
import '../../photos_copy.dart';
import '../../providers/photo_capture_provider.dart';
import '../../providers/photo_context_provider.dart';
import '../../providers/project_photos_provider.dart';
import '../../providers/project_photos_repository_provider.dart';
import '../../repositories/project_photos_repository.dart';
import '../../providers/projects_repository_provider.dart';
import '../../services/photo_capture_service.dart';
import '../../services/project_status_service.dart';
import '../photo_upload_type_sheet.dart';
import 'photo_caption_sheet.dart';
import 'photo_viewer_page.dart';

/// What the photo screens do to photos: add, take the after, caption, delete
/// with Undo, set the cover. Every write is online-only (no offline queue):
/// offline it says so and does nothing.
///
/// The methods read providers through the [ProviderContainer] captured before
/// any `await`, so an Undo tapped after the screen closed still works.
abstract final class PhotoActions {
  static bool _online(ProviderContainer c) =>
      c.read(isOnlineProvider).value ?? true;

  /// True when a write may go ahead; says so otherwise.
  static bool ensureOnline(BuildContext context) {
    final c = ProviderScope.containerOf(context, listen: false);
    final ok = _online(c);
    if (!ok) SnackbarService.showInfo(context, PhotosCopy.offline);
    return ok;
  }

  static Future<String?> _currentPhaseId(
    ProviderContainer c,
    String projectId,
  ) async {
    try {
      final phases = await c.read(photoPhasesProvider(projectId).future);
      return ProjectStatusService.currentPhase(phases)?.id;
    } catch (_) {
      return null; // the photo is then filed under no phase
    }
  }

  static Future<ProjectPhoto?> _upload(
    BuildContext context,
    String projectId,
    PhotoSource source,
    String photoType,
  ) async {
    final c = ProviderScope.containerOf(context, listen: false);
    final capture = c.read(photoCaptureServiceProvider);
    try {
      final CapturedPhoto? shot = source == PhotoSource.camera
          ? await capture.fromCamera()
          : await capture.fromLibrary();
      if (shot == null) return null;
      final phaseId = await _currentPhaseId(c, projectId);
      final saved = await c
          .read(projectPhotosProvider(projectId).notifier)
          .add(shot, photoType: photoType, phaseId: phaseId);
      if (context.mounted) {
        SnackbarService.showSuccess(context, PhotosCopy.photoAdded);
      }
      return saved;
    } catch (_) {
      if (context.mounted) {
        SnackbarService.showError(context, PhotosCopy.uploadFailed);
      }
      return null;
    }
  }

  /// Opens a tapped photo: the slider when it belongs to a finished pair,
  /// else the full-screen viewer.
  static void open(
    BuildContext context,
    String projectId,
    ProjectPhoto photo,
    List<PhotoPair> pairs,
  ) {
    final tagged = photo.photoType == 'before' || photo.photoType == 'after';
    if (tagged) {
      for (final pair in pairs) {
        if (!pair.isPending &&
            (pair.beforePhotoId == photo.id || pair.afterPhotoId == photo.id)) {
          context.push(PhotoPaths.pair(projectId, pair.id));
          return;
        }
      }
    }
    PhotoViewerPage.show(context, projectId: projectId, photoId: photo.id);
  }

  /// Add-photo sheet (type + source), then upload.
  static Future<ProjectPhoto?> add(
    BuildContext context,
    String projectId,
  ) async {
    if (!ensureOnline(context)) return null;
    final choice = await showPhotoUploadTypeSheet(context);
    if (choice == null || !context.mounted) return null;
    return _upload(context, projectId, choice.source, choice.photoType);
  }

  /// "Take the after now": the camera, tagged as an after photo.
  static Future<ProjectPhoto?> takeAfter(
    BuildContext context,
    String projectId,
  ) async {
    if (!ensureOnline(context)) return null;
    return _upload(context, projectId, PhotoSource.camera, 'after');
  }

  /// Edit-caption sheet, then save.
  static Future<void> editCaption(
    BuildContext context,
    String projectId,
    ProjectPhoto photo,
  ) async {
    if (!ensureOnline(context)) return;
    final c = ProviderScope.containerOf(context, listen: false);
    final text = await showPhotoCaptionSheet(context, initial: photo.caption);
    if (text == null || !context.mounted) return;
    try {
      await c
          .read(projectPhotosProvider(projectId).notifier)
          .setCaption(photo.id, text);
    } catch (_) {
      if (context.mounted) {
        SnackbarService.showError(context, PhotosCopy.saveFailed);
      }
    }
  }

  /// Deletes the photo and offers Undo; the files go once the window is over.
  static Future<bool> delete(
    BuildContext context,
    String projectId,
    ProjectPhoto photo,
  ) async {
    if (!ensureOnline(context)) return false;
    final c = ProviderScope.containerOf(context, listen: false);
    final notifier = c.read(projectPhotosProvider(projectId).notifier);
    final repo = c.read(projectPhotosRepositoryProvider);
    final DeletedPhoto deleted;
    try {
      deleted = await notifier.remove(photo);
    } catch (_) {
      if (context.mounted) {
        SnackbarService.showError(context, PhotosCopy.saveFailed);
      }
      return false;
    }
    var undone = false;
    Timer(AuroraDurations.undoDelete, () {
      if (!undone) unawaited(_purge(repo, photo));
    });
    if (context.mounted) {
      SnackbarService.showUndo(
        context,
        message: PhotosCopy.photoDeleted,
        duration: AuroraDurations.undoDelete,
        onUndo: () async {
          undone = true;
          try {
            await c
                .read(projectPhotosProvider(projectId).notifier)
                .restore(deleted);
          } catch (_) {
            // the row is gone for good; the files go with the timer's twin
            undone = false;
            unawaited(_purge(repo, photo));
          }
        },
      );
    }
    return true;
  }

  static Future<void> _purge(
    ProjectPhotosRepository repo,
    ProjectPhoto photo,
  ) async {
    try {
      await repo.purgePhotoFiles(photo);
    } catch (_) {
      // note: orphaned files are harmless
    }
  }

  /// Makes the photo the project cover, or clears the cover when [clear].
  static Future<bool> setCover(
    BuildContext context,
    String projectId,
    ProjectPhoto photo, {
    bool clear = false,
  }) async {
    if (!ensureOnline(context)) return false;
    final c = ProviderScope.containerOf(context, listen: false);
    try {
      await c
          .read(projectsRepositoryProvider)
          .setCoverPhoto(projectId, clear ? null : photo.storagePath);
      c.invalidate(photoProjectProvider(projectId));
      if (context.mounted && !clear) {
        SnackbarService.showSuccess(context, PhotosCopy.coverSet);
      }
      return true;
    } catch (_) {
      if (context.mounted) {
        SnackbarService.showError(context, PhotosCopy.saveFailed);
      }
      return false;
    }
  }
}
