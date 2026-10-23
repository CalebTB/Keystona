import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/shutoff_local.dart';
import '../models/utility_shutoff.dart';
import '../presenters/shutoff_form_values.dart';
import '../presenters/shutoff_local_values.dart';
import '../presenters/shutoff_photo_draft.dart';
import '../repositories/emergency_repository.dart';
import 'emergency_repository_provider.dart';

part 'shutoff_actions.g.dart';

/// What a save did. [photoFailures] counts photos that did not upload: the
/// main save stands without them.
class ShutoffSaveResult<T> {
  const ShutoffSaveResult(this.saved, {this.photoFailures = 0});

  final T saved;
  final int photoFailures;
}

/// Writes the Setup and Local sheets make, through the repository. Services
/// throw; the sheet catches and shows a snackbar.
class ShutoffActions {
  const ShutoffActions(this._repo);

  final EmergencyRepository _repo;

  /// Saves the shutoff, marks it ready when it was not, then applies photo
  /// changes. A photo failure never undoes the save.
  Future<ShutoffSaveResult<UtilityShutoff>> saveSetup({
    required ShutoffFormValues values,
    required List<ShutoffPhotoDraft> photos,
  }) async {
    var saved = await _repo.saveShutoff(values.toMap());
    if (!saved.isComplete) saved = await _repo.markReady(saved.id);
    final failures = await _applyPhotos(saved.id, null, photos);
    return ShutoffSaveResult(saved, photoFailures: failures);
  }

  Future<ShutoffSaveResult<ShutoffLocal>> saveLocal({
    required String shutoffId,
    required ShutoffLocal? existing,
    required ShutoffLocalValues values,
    required List<ShutoffPhotoDraft> photos,
  }) async {
    final ShutoffLocal saved;
    if (existing == null) {
      saved = await _repo.addLocalShutoff(
        shutoffId: shutoffId,
        label: values.label.trim(),
        locationDescription: values.where.trim(),
        handleType: values.handle,
        turnDirection: values.turn,
        notes: values.notes.trim().isEmpty ? null : values.notes.trim(),
      );
    } else {
      saved = await _repo.updateLocalShutoff(existing.id, values.toMap());
    }
    final failures = await _applyPhotos(shutoffId, saved.id, photos);
    return ShutoffSaveResult(saved, photoFailures: failures);
  }

  Future<void> deleteLocal(String localId) =>
      _repo.deleteLocalShutoff(localId);

  Future<int> _applyPhotos(
    String shutoffId,
    String? localId,
    List<ShutoffPhotoDraft> drafts,
  ) async {
    var failures = 0;
    for (final draft in drafts.where((d) => d.changed)) {
      try {
        final old = draft.existing;
        if (old != null) await _repo.removePhoto(old.id);
        final bytes = draft.picked;
        if (bytes != null) {
          await _repo.addPhoto(
            shutoffId: shutoffId,
            localId: localId,
            photoType: draft.photoType,
            bytes: bytes,
          );
        }
      } catch (_) {
        failures++;
      }
    }
    return failures;
  }
}

@riverpod
ShutoffActions shutoffActions(Ref ref) =>
    ShutoffActions(ref.watch(emergencyRepositoryProvider));
