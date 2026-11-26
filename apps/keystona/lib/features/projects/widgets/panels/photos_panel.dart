import '../../../../core/widgets/aurora/aurora_reveal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_projects_photos.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/loading_skeleton_card.dart';
import '../../models/photo_pair.dart';
import '../../models/project.dart';
import '../../models/project_photo.dart';
import '../../models/project_phase.dart';
import '../../photo_paths.dart';
import '../../photos_copy.dart';
import '../../providers/photo_context_provider.dart';
import '../../providers/photo_pairs_provider.dart';
import '../../providers/project_photos_provider.dart';
import '../../services/photo_format.dart';
import '../../services/photo_grouping_service.dart';
import '../photos/photo_actions.dart';
import '../photos/photo_tile.dart';

/// Photos section of ProjectDetail: a six-tile mosaic, "See all N photos"
/// and, once there is a finished pair, a "Before & after" row.
class PhotosPanel extends ConsumerWidget {
  const PhotosPanel({super.key, required this.project});

  final Project project;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = project.id;
    final photos = ref.watch(projectPhotosProvider(id));
    final pairs = ref.watch(projectPairsProvider(id)).value ?? const <PhotoPair>[];
    final phases = ref.watch(photoPhasesProvider(id)).value ?? const <ProjectPhase>[];
    final list = photos.value;
    if (list == null && photos.hasError) {
      return _LoadFailed(onRetry: () => ref.invalidate(projectPhotosProvider(id)));
    }
    return AuroraSkeletonSwitcher(
      loading: list == null,
      skeleton: const _PanelSkeleton(),
      child: list == null
          ? const SizedBox.shrink()
          : _loaded(context, list, pairs, phases),
    );
  }

  Widget _loaded(
    BuildContext context,
    List<ProjectPhoto> list,
    List<PhotoPair> pairs,
    List<ProjectPhase> phases,
  ) {
    final id = project.id;
    if (list.isEmpty) {
      return EmptyState(
        icon: Icons.photo_camera_outlined,
        title: PhotosCopy.emptyTitle,
        subtitle: PhotosCopy.emptySubtitle,
        actionLabel: PhotosCopy.emptyAction,
        onAction: () => PhotoActions.add(context, id),
      );
    }
    return _Content(
      projectId: id,
      photos: list,
      pairs: pairs,
      phases: phases,
      start: PhotoGroupingService.projectStart(
        actualStart: project.actualStartDate,
        plannedStart: project.plannedStartDate,
        photos: list,
      ),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({
    required this.projectId,
    required this.photos,
    required this.pairs,
    required this.phases,
    required this.start,
  });

  final String projectId;
  final List<ProjectPhoto> photos;
  final List<PhotoPair> pairs;
  final List<ProjectPhase> phases;
  final DateTime start;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final today = DateTime.now();
    final finished = pairs.where((p) => !p.isPending).firstOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GridView.count(
          crossAxisCount: AuroraPhotosSizes.panelColumns,
          mainAxisSpacing: a.of(AuroraPhotosSizes.panelGap),
          crossAxisSpacing: a.of(AuroraPhotosSizes.panelGap),
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            for (final p in photos.take(AuroraPhotosSizes.panelTiles))
              PhotoTile(
                key: ValueKey(p.id),
                url: p.signedThumbUrl ?? p.signedUrl,
                cacheKey: p.thumbnailPath ?? p.storagePath,
                semanticLabel: PhotosCopy.photoLabel(null, PhotoFormat.date(p.date)),
                caption: PhotoGroupingService.panelCaption(p, phases, start, today),
                radius: AuroraRadius.md,
                onTap: () => PhotoActions.open(context, projectId, p, pairs),
              ),
          ],
        ),
        SizedBox(height: a.of(AuroraSpacing.space5)),
        _OutlineRow(
          label: PhotosCopy.seeAll(photos.length),
          centered: true,
          radius: AuroraRadius.full,
          onTap: () => context.push(PhotoPaths.photos(projectId)),
        ),
        if (finished != null) ...[
          SizedBox(height: a.of(AuroraSpacing.space3)),
          _OutlineRow(
            label: PhotosCopy.beforeAfter,
            icon: Icons.view_column_outlined,
            radius: AuroraRadius.lg,
            onTap: () => context.push(PhotoPaths.pair(projectId, finished.id)),
          ),
        ],
      ],
    );
  }
}

class _OutlineRow extends StatelessWidget {
  const _OutlineRow({
    required this.label,
    required this.radius,
    required this.onTap,
    this.icon,
    this.centered = false,
  });

  final String label;
  final BorderRadius radius;
  final VoidCallback onTap;
  final IconData? icon;
  final bool centered;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return AuroraPressable(
      onTap: onTap,
      semanticLabel: label,
      child: Container(
        constraints: BoxConstraints(minHeight: a.minControl(AuroraSizes.minTouch)),
        padding: a.symmetric(horizontal: AuroraSpacing.space6),
        decoration: BoxDecoration(
          borderRadius: radius,
          border: Border.all(color: AuroraColors.inkBorder, width: AuroraBorders.regular),
        ),
        child: Row(
          mainAxisAlignment: centered ? MainAxisAlignment.center : MainAxisAlignment.start,
          children: [
            if (icon != null) ...[
              Icon(icon, size: a.of(AuroraIconSizes.lg), color: AuroraColors.ink),
              SizedBox(width: a.of(AuroraSpacing.space5)),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AuroraType.buttonSm,
              ),
            ),
            if (!centered) ...[
              const Spacer(),
              Icon(
                Icons.chevron_right,
                size: a.of(AuroraIconSizes.xl),
                color: AuroraColors.inkSecondary,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PanelSkeleton extends StatelessWidget {
  const _PanelSkeleton();

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return GridView.count(
      crossAxisCount: AuroraPhotosSizes.panelColumns,
      mainAxisSpacing: a.of(AuroraPhotosSizes.panelGap),
      crossAxisSpacing: a.of(AuroraPhotosSizes.panelGap),
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        for (var i = 0; i < AuroraPhotosSizes.panelTiles; i++)
          const LoadingSkeletonCard(height: double.infinity, borderRadius: AuroraRadius.md),
      ],
    );
  }
}

class _LoadFailed extends StatelessWidget {
  const _LoadFailed({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Padding(
      padding: a.symmetric(vertical: AuroraSpacing.space7),
      child: Column(
        children: [
          Text(PhotosCopy.loadError, textAlign: TextAlign.center, style: AuroraType.body),
          SizedBox(height: a.of(AuroraSpacing.space3)),
          AuroraPressable(
            onTap: onRetry,
            semanticLabel: PhotosCopy.tryAgain,
            enforceTouchTarget: true,
            child: Text(
              PhotosCopy.tryAgain,
              style: AuroraType.buttonSm.copyWith(color: AuroraColors.cobalt),
            ),
          ),
        ],
      ),
    );
  }
}
