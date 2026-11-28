import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/aurora_motion.dart';
import '../../../core/theme/aurora_projects_photos.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/widgets/aurora/aurora_sheet.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_skeleton_card.dart';
import '../../../core/widgets/snackbar_service.dart';
import '../models/photo_pair.dart';
import '../models/project_photo.dart';
import '../../../services/providers/service_providers.dart';
import '../photo_paths.dart';
import '../photos_copy.dart';
import '../providers/photo_context_provider.dart';
import '../providers/photo_pairs_provider.dart';
import '../providers/project_photos_provider.dart';
import '../providers/project_share_providers.dart';
import '../services/photo_grouping_service.dart';
import '../widgets/photos/pair_compare_actions.dart';
import '../widgets/photos/pair_compare_info.dart';
import '../widgets/photos/pair_compare_nav.dart';
import '../widgets/photos/pair_compare_top_bar.dart';
import '../widgets/photos/pair_slider.dart';
import '../widgets/photos/photo_actions.dart';
import '../widgets/photos/photo_caption_sheet.dart';

/// Before / after slider for one pair, with previous / next between the
/// project's finished pairs.
///
/// Route: /projects/:projectId/photos/pairs/:pairId
class PhotoComparisonScreen extends ConsumerStatefulWidget {
  const PhotoComparisonScreen({
    super.key,
    required this.projectId,
    required this.pairId,
  });

  final String projectId;
  final String pairId;

  @override
  ConsumerState<PhotoComparisonScreen> createState() =>
      _PhotoComparisonScreenState();
}

class _PhotoComparisonScreenState extends ConsumerState<PhotoComparisonScreen> {
  static const _middle = 0.5;

  String? _pairId;
  double _position = _middle;

  String get _id => widget.projectId;

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(PhotoPaths.photos(_id));
    }
  }

  void _step(List<PairRow> rows, int from, int by) {
    setState(() {
      _pairId = rows[from + by].pair.id;
      _position = _middle;
    });
  }

  String _hint() {
    if (_position < AuroraPhotosSizes.hintLow) return PhotosCopy.allAfter;
    if (_position > AuroraPhotosSizes.hintHigh) return PhotosCopy.allBefore;
    return PhotosCopy.dragToCompare;
  }

  Future<void> _share(PairRow row, ProjectPhoto after) async {
    if (!PhotoActions.ensureOnline(context)) return;
    final sharer = ref.read(projectPairSharerProvider);
    var shared = false;
    try {
      shared = await sharer.share(
        projectId: _id,
        beforePath: row.before.storagePath,
        afterPath: after.storagePath,
      );
    } catch (_) {
      // note: one message covers every failure
    }
    if (!shared && mounted) {
      SnackbarService.showError(context, PhotosCopy.shareFailed);
    }
  }

  Future<void> _more(PairRow row) async {
    if (!PhotoActions.ensureOnline(context)) return;
    final c = ProviderScope.containerOf(context, listen: false);
    final index = await AuroraSheet.actionSheet(
      context,
      title: row.name,
      actions: const [
        AuroraSheetAction(label: PhotosCopy.rename, icon: Icons.edit_outlined),
        AuroraSheetAction(
          label: PhotosCopy.changePhotos,
          icon: Icons.swap_horiz,
        ),
        AuroraSheetAction(
          label: PhotosCopy.deletePair,
          icon: Icons.delete_outline,
          destructive: true,
        ),
      ],
    );
    if (index == null || !mounted) return;
    switch (index) {
      case 0:
        await showPhotoCaptionSheet(
          context,
          initial: row.pair.name,
          title: PhotosCopy.rename,
          label: PhotosCopy.nameLabel,
          allowEmpty: false,
          save: (name) => c
              .read(projectPairsProvider(_id).notifier)
              .rename(row.pair.id, name.trim()),
        );
      case 1:
        context.push(PhotoPaths.pairEdit(_id, row.pair.id));
      default:
        await _delete(row.pair, c);
    }
  }

  Future<void> _delete(PhotoPair pair, ProviderContainer c) async {
    try {
      await c.read(projectPairsProvider(_id).notifier).remove(pair);
    } catch (_) {
      if (mounted) SnackbarService.showError(context, PhotosCopy.saveFailed);
      return;
    }
    if (!mounted) return;
    SnackbarService.showUndo(
      context,
      message: PhotosCopy.pairDeleted,
      duration: AuroraMotion.undoDelete,
      onUndo: () async {
        try {
          await c.read(projectPairsProvider(_id).notifier).restore(pair);
        } catch (_) {
          // note: the pair is gone; the photos are untouched
        }
      },
    );
    _back();
  }

  @override
  Widget build(BuildContext context) {
    // Keeps the connectivity stream alive so PhotoActions can read it.
    ref.watch(isOnlineProvider);
    final photos = ref.watch(projectPhotosProvider(_id));
    final pairs = ref.watch(projectPairsProvider(_id));
    final phases = ref.watch(photoPhasesProvider(_id)).value ?? const [];
    final project = ref.watch(photoProjectProvider(_id)).value;
    final list = photos.value;
    final pairList = pairs.value;
    if (list == null || pairList == null) {
      final failed = photos.hasError || pairs.hasError;
      return _Frame(
        child: failed
            ? ErrorView(
                message: PhotosCopy.loadError,
                onRetry: () {
                  ref.invalidate(projectPhotosProvider(_id));
                  ref.invalidate(projectPairsProvider(_id));
                },
              )
            : const _CompareSkeleton(),
      );
    }
    final start = PhotoGroupingService.projectStart(
      actualStart: project?.actualStartDate,
      plannedStart: project?.plannedStartDate,
      photos: list,
    );
    final rows = PhotoGroupingService.pairRows(
      pairs: pairList,
      photos: list,
      phases: phases,
      start: start,
    ).where((r) => !r.isPending).toList();
    final wanted = _pairId ?? widget.pairId;
    final at = rows.indexWhere((r) => r.pair.id == wanted);
    if (at < 0) {
      return _Frame(
        child: ErrorView(
          message: PhotosCopy.compareMissing,
          onRetry: _back,
          retryLabel: PhotosCopy.compareBack,
        ),
      );
    }
    final row = rows[at];
    final after = row.after!;
    final a = context.aurora;
    final isCover = project?.coverPhotoPath == after.storagePath;
    return _Frame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: a.symmetric(horizontal: AuroraSpacing.screenPadH),
            child: PairCompareTopBar(
              name: row.name,
              onBack: _back,
              onMore: () => _more(row),
            ),
          ),
          _SliderBox(
            child: PairSlider(
              before: row.before,
              after: after,
              position: _position,
              onPosition: (v) => setState(() => _position = v),
              beforeLabel: PhotosCopy.beforeDay(row.beforeDay),
              afterLabel: PhotosCopy.afterDay(row.afterDay ?? 0),
              semanticLabel: row.name,
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              a.of(AuroraSpacing.screenPadH),
              a.of(AuroraSpacing.space8),
              a.of(AuroraSpacing.screenPadH),
              a.of(AuroraSpacing.screenPadBottom),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PairCompareInfo(
                  gap: PhotosCopy.daysApart(row.gapDays ?? 0),
                  hint: _hint(),
                  meta: row.compareMeta(
                    (p) => PhotoGroupingService.phaseName(p.phaseId, phases),
                  ),
                ),
                SizedBox(height: a.of(AuroraSpacing.space6)),
                PairCompareNav(
                  count: rows.length,
                  index: at,
                  onStep: (by) => _step(rows, at, by),
                ),
                SizedBox(height: a.of(AuroraSpacing.space6)),
                PairCompareActions(
                  isCover: isCover,
                  onShare: () => _share(row, after),
                  onCover: () => PhotoActions.setCover(
                    context,
                    _id,
                    after,
                    clear: isCover,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Dark page: ink ground, safe area, scrolls when the screen is short.
class _Frame extends StatelessWidget {
  const _Frame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Scaffold(
      backgroundColor: AuroraPhotosColors.viewerBackdrop,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: a.contentMaxWidth),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

/// The slider area: as tall as the photos want, but never more than most of
/// the screen (a landscape phone scrolls instead of filling it).
class _SliderBox extends StatelessWidget {
  const _SliderBox({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.sizeOf(context).height;
    return Padding(
      padding: EdgeInsets.only(top: context.aurora.of(AuroraSpacing.space3)),
      child: LayoutBuilder(
        builder: (context, box) {
          final natural = box.maxWidth / AuroraPhotosSizes.compareAspect;
          final cap = screenHeight * AuroraPhotosSizes.compareMaxHeightFraction;
          return SizedBox(height: natural < cap ? natural : cap, child: child);
        },
      ),
    );
  }
}

class _CompareSkeleton extends StatelessWidget {
  const _CompareSkeleton();

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Padding(
      padding: a.all(AuroraSpacing.screenPadH),
      child: Column(
        children: [
          LoadingSkeletonCard(height: a.of(AuroraSpacing.space10)),
          SizedBox(height: a.of(AuroraSpacing.space5)),
          AspectRatio(
            aspectRatio: AuroraPhotosSizes.compareAspect,
            child: const LoadingSkeletonCard(height: double.infinity),
          ),
          SizedBox(height: a.of(AuroraSpacing.space8)),
          LoadingSkeletonCard(height: a.of(AuroraSpacing.space10)),
        ],
      ),
    );
  }
}
