import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/aurora/aurora_arch_refresh.dart';
import '../../../core/widgets/aurora/aurora_reveal.dart';
import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_view.dart';
import '../models/photo_pair.dart';
import '../models/project.dart';
import '../models/project_journal_note.dart';
import '../models/project_phase.dart';
import '../models/project_photo.dart';
import '../../../services/providers/service_providers.dart';
import '../photo_paths.dart';
import '../photos_copy.dart';
import '../providers/photo_context_provider.dart';
import '../providers/photo_pairs_provider.dart';
import '../providers/project_photos_provider.dart';
import '../services/photo_format.dart';
import '../services/photo_grouping_service.dart';
import '../widgets/photos/photo_actions.dart';
import '../widgets/photos/photo_segmented_control.dart';
import '../widgets/photos/photos_add_pill.dart';
import '../widgets/photos/photos_grid_view.dart';
import '../widgets/photos/photos_header.dart';
import '../widgets/photos/photos_pairs_view.dart';
import '../widgets/photos/photos_skeleton.dart';
import '../widgets/photos/photos_timeline_view.dart';
import '../widgets/photos/photos_top_bar.dart';

/// Photos of one project in three views: Grid (by phase), Pairs and Timeline.
///
/// Route: /projects/:projectId/photos
class ProjectPhotosScreen extends ConsumerStatefulWidget {
  const ProjectPhotosScreen({super.key, required this.projectId});

  final String projectId;

  @override
  ConsumerState<ProjectPhotosScreen> createState() =>
      _ProjectPhotosScreenState();
}

class _ProjectPhotosScreenState extends ConsumerState<ProjectPhotosScreen> {
  static const _grid = 0;
  static const _pairs = 1;
  static const _timeline = 2;

  int _view = _grid;
  final Set<String?> _expanded = {};

  String get _id => widget.projectId;

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(PhotoPaths.detail(_id));
    }
  }

  Future<void> _refresh() async {
    ref.invalidate(photoPhasesProvider(_id));
    ref.invalidate(photoDayNotesProvider(_id));
    await Future.wait([
      ref.read(projectPhotosProvider(_id).notifier).refresh(),
      ref.read(projectPairsProvider(_id).notifier).refresh(),
    ]);
  }

  void _openPhoto(ProjectPhoto photo) => PhotoActions.open(
    context,
    _id,
    photo,
    ref.read(projectPairsProvider(_id)).value ?? const [],
  );

  void _openPair(PairRow row) => context.push(
    row.isPending
        ? PhotoPaths.pairEdit(_id, row.pair.id)
        : PhotoPaths.pair(_id, row.pair.id),
  );

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final project = ref.watch(photoProjectProvider(_id)).value;
    // Keeps the connectivity stream alive so PhotoActions can read it.
    ref.watch(isOnlineProvider);
    final photos = ref.watch(projectPhotosProvider(_id));
    final pairs = ref.watch(projectPairsProvider(_id)).value ?? const [];
    final phases = ref.watch(photoPhasesProvider(_id)).value ?? const [];
    final notes = ref.watch(photoDayNotesProvider(_id)).value ?? const [];
    final list = photos.value;
    return Scaffold(
      backgroundColor: AuroraColors.paper,
      body: SafeArea(
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            AuroraArchRefresh(onRefresh: _refresh),
            SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: a.contentMaxWidth),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      a.of(AuroraSpacing.screenPadH),
                      a.of(AuroraSpacing.screenPadTop),
                      a.of(AuroraSpacing.screenPadH),
                      a.of(AuroraSpacing.screenPadBottom),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        PhotosTopBar(
                          backLabel: project?.name ?? PhotosCopy.title,
                          onBack: _back,
                          trailing: PhotosAddPill(
                            onTap: () => PhotoActions.add(context, _id),
                          ),
                        ),
                        SizedBox(height: a.of(AuroraSpacing.space3)),
                        PhotosHeader(
                          eyebrow: project?.name ?? '',
                          summary: _summary(list, pairs.length),
                        ),
                        SizedBox(height: a.of(AuroraSpacing.space7)),
                        ..._body(photos, list, pairs, phases, notes, project),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _summary(List<ProjectPhoto>? list, int pairCount) {
    if (list == null || list.isEmpty) return '';
    final dates = list.map((p) => p.date).toList()..sort();
    return [
      PhotosCopy.photosCount(list.length),
      PhotosCopy.pairsCount(pairCount),
      PhotoFormat.range(dates.first, dates.last),
    ].join(' · ');
  }

  List<Widget> _body(
    AsyncValue<List<ProjectPhoto>> photos,
    List<ProjectPhoto>? list,
    List<PhotoPair> pairs,
    List<ProjectPhase> phases,
    List<ProjectJournalNote> notes,
    Project? project,
  ) {
    if (list == null && photos.hasError) {
      return [
        ErrorView(
          message: PhotosCopy.loadError,
          onRetry: () => ref.invalidate(projectPhotosProvider(_id)),
        ),
      ];
    }
    return [
      AuroraSkeletonSwitcher(
        loading: list == null,
        skeleton: const PhotosSkeleton(),
        child: list == null
            ? const SizedBox.shrink()
            : _loaded(list, pairs, phases, notes, project),
      ),
    ];
  }

  Widget _loaded(
    List<ProjectPhoto> list,
    List<PhotoPair> pairs,
    List<ProjectPhase> phases,
    List<ProjectJournalNote> notes,
    Project? project,
  ) {
    final a = context.aurora;
    if (list.isEmpty) {
      return AuroraRevealItem(
        index: 0,
        child: EmptyState(
          icon: Icons.photo_camera_outlined,
          title: PhotosCopy.emptyTitle,
          subtitle: PhotosCopy.emptySubtitle,
          actionLabel: PhotosCopy.emptyAction,
          onAction: () => PhotoActions.add(context, _id),
        ),
      );
    }
    final start = PhotoGroupingService.projectStart(
      actualStart: project?.actualStartDate,
      plannedStart: project?.plannedStartDate,
      photos: list,
    );
    final rows = PhotoGroupingService.pairRows(
      pairs: pairs,
      photos: list,
      phases: phases,
      start: start,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AuroraRevealItem(
          index: 0,
          child: PhotoSegmentedControl(
            labels: [
              PhotosCopy.viewGrid,
              PhotosCopy.pairsTab(rows.length),
              PhotosCopy.viewTimeline,
            ],
            selected: _view,
            onChanged: (i) => setState(() => _view = i),
          ),
        ),
        SizedBox(height: a.of(AuroraSpacing.space8)),
        AuroraRevealItem(
          index: 1,
          child: switch (_view) {
            _pairs => PhotosPairsView(
              rows: rows,
              onOpen: _openPair,
              onMake: () => context.push(PhotoPaths.pairNew(_id)),
            ),
            _timeline => PhotosTimelineView(
              days: PhotoGroupingService.days(
                photos: list,
                phases: phases,
                pairs: pairs,
                notes: notes,
                start: start,
              ),
              onPhotoTap: _openPhoto,
            ),
            _ => PhotosGridView(
              sections: PhotoGroupingService.sections(list, phases),
              expanded: _expanded,
              onPhotoTap: _openPhoto,
              onMore: (s) => setState(() => _expanded.add(s.id)),
              onAdd: (_) => PhotoActions.add(context, _id),
            ),
          },
        ),
      ],
    );
  }
}
