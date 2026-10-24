import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/aurora_projects_photos.dart';
import '../../models/project_photo.dart';
import '../../photos_copy.dart';
import '../../providers/photo_context_provider.dart';
import '../../providers/project_photos_provider.dart';
import '../../services/photo_format.dart';
import '../../services/photo_grouping_service.dart';
import 'photo_actions.dart';
import 'photo_image.dart';
import 'photo_viewer_bottom.dart';
import 'photo_viewer_top_bar.dart';

/// Full-screen photo viewer: swipe between the project's photos, pinch to
/// zoom, tap to hide the controls, and the Set as cover / Edit caption /
/// Delete actions. Open it with [show].
class PhotoViewerPage extends ConsumerStatefulWidget {
  const PhotoViewerPage({
    super.key,
    required this.projectId,
    required this.startPhotoId,
  });

  final String projectId;
  final String startPhotoId;

  static Future<void> show(
    BuildContext context, {
    required String projectId,
    required String photoId,
  }) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => PhotoViewerPage(projectId: projectId, startPhotoId: photoId),
      ),
    );
  }

  @override
  ConsumerState<PhotoViewerPage> createState() => _PhotoViewerPageState();
}

class _PhotoViewerPageState extends ConsumerState<PhotoViewerPage> {
  PageController? _pages;
  int _index = 0;
  bool _chrome = true;

  @override
  void dispose() {
    _pages?.dispose();
    super.dispose();
  }

  PageController _controllerFor(List<ProjectPhoto> photos) {
    final existing = _pages;
    if (existing != null) return existing;
    final start = photos.indexWhere((p) => p.id == widget.startPhotoId);
    _index = start < 0 ? 0 : start;
    return _pages = PageController(initialPage: _index);
  }

  Future<void> _delete(ProjectPhoto photo, int count) async {
    final done = await PhotoActions.delete(context, widget.projectId, photo);
    if (done && mounted && count <= 1) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final photos = ref.watch(projectPhotosProvider(widget.projectId)).value ??
        const <ProjectPhoto>[];
    final phases = ref.watch(photoPhasesProvider(widget.projectId)).value ?? const [];
    final cover = ref.watch(photoProjectProvider(widget.projectId)).value?.coverPhotoPath;
    if (photos.isEmpty) {
      return const Scaffold(backgroundColor: AuroraPhotosColors.viewerBackdrop);
    }
    final pages = _controllerFor(photos);
    final index = _index.clamp(0, photos.length - 1);
    final photo = photos[index];
    return Scaffold(
      backgroundColor: AuroraPhotosColors.viewerBackdrop,
      body: GestureDetector(
        onTap: () => setState(() => _chrome = !_chrome),
        onVerticalDragEnd: (d) {
          if ((d.primaryVelocity ?? 0) > AuroraPhotosSizes.closeVelocity) context.pop();
        },
        child: Stack(
          fit: StackFit.expand,
          children: [
            PageView.builder(
              controller: pages,
              itemCount: photos.length,
              onPageChanged: (i) => setState(() => _index = i),
              itemBuilder: (_, i) => InteractiveViewer(
                maxScale: AuroraPhotosSizes.maxZoom,
                child: PhotoImage(
                  url: photos[i].signedUrl,
                  cacheKey: photos[i].storagePath,
                  fit: BoxFit.contain,
                ),
              ),
            ),
            if (_chrome) ...[
              Align(
                alignment: Alignment.topCenter,
                child: PhotoViewerTopBar(
                  position: PhotosCopy.ofCount(index + 1, photos.length),
                  onClose: () => context.pop(),
                ),
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: PhotoViewerBottom(
                  caption: photo.caption ?? PhotosCopy.noCaption,
                  meta: [
                    PhotoGroupingService.phaseName(photo.phaseId, phases),
                    PhotoFormat.date(photo.date),
                  ].join(' · '),
                  photos: photos,
                  index: index,
                  isCover: cover == photo.storagePath,
                  onPick: pages.jumpToPage,
                  onCover: () => PhotoActions.setCover(context, widget.projectId, photo),
                  onCaption: () =>
                      PhotoActions.editCaption(context, widget.projectId, photo),
                  onDelete: () => _delete(photo, photos.length),
                ),
              ),
            ] else
              Align(
                alignment: Alignment.bottomCenter,
                child: SafeArea(
                  child: Text(
                    PhotosCopy.viewerHidden,
                    textAlign: TextAlign.center,
                    style: AuroraPhotosType.viewerMeta
                        .copyWith(color: AuroraPhotosColors.onViewerHint),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
