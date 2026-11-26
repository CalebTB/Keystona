import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/widgets/aurora/aurora_arch_refresh.dart';
import '../../../core/widgets/aurora/aurora_reveal.dart';
import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_projects_shell.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/snackbar_service.dart';
import '../../../services/providers/service_providers.dart';
import '../models/project_photo.dart';
import '../presenters/project_done_view.dart';
import '../presenters/project_lifecycle_flow.dart';
import '../presenters/project_routes.dart';
import '../projects_copy.dart';
import '../providers/project_actions_provider.dart';
import '../providers/project_detail_data_provider.dart';
import '../providers/project_detail_provider.dart';
import '../services/project_plan_service.dart';
import '../widgets/project_detail_header.dart';
import '../widgets/project_detail_skeleton.dart';
import '../widgets/project_done_banner.dart';
import '../widgets/project_done_money.dart';
import '../widgets/project_done_next_time.dart';
import '../widgets/project_done_pair.dart';
import '../widgets/project_done_stats.dart';
import '../widgets/project_done_workers.dart';
import '../widgets/project_next_time_sheet.dart';
import '../widgets/project_segmented_control.dart';
import '../widgets/project_top_bar.dart';
import '../widgets/share/project_share_args.dart';
import '../widgets/share/project_share_sheet.dart';
import 'project_detail_screen.dart';

/// A finished project: the win, the before / after, what it cost and who
/// did the work. Shown for status `completed`; any other status shows
/// [ProjectDetailScreen].
class ProjectDoneScreen extends ConsumerStatefulWidget {
  const ProjectDoneScreen({super.key, required this.projectId});

  final String projectId;

  @override
  ConsumerState<ProjectDoneScreen> createState() => _ProjectDoneScreenState();
}

class _ProjectDoneScreenState extends ConsumerState<ProjectDoneScreen> {
  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.projects);
    }
  }

  /// Tabs 1-3 are links to other screens; tab 0 is this one.
  void _openTab(int index) {
    final id = widget.projectId;
    switch (index) {
      case 1:
        context.push(ProjectRoutes.budget(id));
      case 2:
        context.push(ProjectRoutes.phases(id));
      case 3:
        context.push(ProjectRoutes.notes(id));
    }
  }

  Future<void> _editNextTime(ProjectDoneData data) async {
    if (!(ref.read(isOnlineProvider).value ?? true)) {
      SnackbarService.showWarning(context, ProjectsCopy.needsConnection);
      return;
    }
    final actions = ref.read(projectActionsProvider);
    final text = await ProjectNextTimeSheet.show(
      context,
      initial: data.project.nextTimeNotes,
    );
    if (text == null || !mounted) return;
    try {
      await actions.update(widget.projectId, {
        'next_time_notes': text.isEmpty ? null : text,
      });
    } catch (_) {
      if (mounted) SnackbarService.showError(context, ProjectsCopy.saveFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(projectActionsProvider);
    ref.watch(isOnlineProvider);
    final async = ref.watch(projectDoneDataProvider(widget.projectId));
    final data = async.value;
    if (data != null && data.project.status != 'completed') {
      return ProjectDetailScreen(projectId: widget.projectId);
    }
    final a = context.aurora;
    return Scaffold(
      backgroundColor: AuroraColors.paper,
      body: SafeArea(
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            AuroraArchRefresh(
              onRefresh: () => ref
                  .read(projectDetailProvider(widget.projectId).notifier)
                  .refresh(),
            ),
            if (data == null && async.hasError)
              SliverFillRemaining(
                hasScrollBody: false,
                child: ErrorView(
                  title: async.error is ProjectNotFoundException
                      ? ProjectsCopy.notFoundTitle
                      : null,
                  message: async.error is ProjectNotFoundException
                      ? ProjectsCopy.notFoundBody
                      : ProjectsCopy.detailError,
                  onRetry: async.error is ProjectNotFoundException
                      ? null
                      : () => ref.invalidate(
                          projectDoneDataProvider(widget.projectId),
                        ),
                ),
              )
            else
              SliverToBoxAdapter(
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: a.contentMaxWidth),
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        a.of(AuroraSpacing.screenPadH),
                        a.of(AuroraSpacing.screenPadTop),
                        a.of(AuroraSpacing.screenPadH),
                        a.of(AuroraProjectSizes.pageBottom),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          ProjectTopBar(
                            backLabel: ProjectsCopy.backToProjects,
                            onBack: _back,
                            actions: [
                              if (data != null) ...[
                                ProjectBarAction(
                                  label: ProjectsCopy.share,
                                  icon: Icons.ios_share_rounded,
                                  onTap: () => ProjectShareSheet.show(
                                    context,
                                    ProjectShareArgs.of(data),
                                  ),
                                ),
                                ProjectBarAction(
                                  label: ProjectsCopy.edit,
                                  onTap: () => ProjectLifecycleFlow(
                                    context: context,
                                    ref: ref,
                                    project: data.project,
                                    phases: data.phases,
                                    onGone: _back,
                                  ).openMenu(),
                                ),
                              ],
                            ],
                          ),
                          AuroraSkeletonSwitcher(
                            loading: data == null,
                            skeleton: const ProjectDetailSkeleton(),
                            child: data == null
                                ? const SizedBox.shrink()
                                : _Body(
                                    data: data,
                                    onTab: _openTab,
                                    onNextTime: () => _editNextTime(data),
                                  ),
                          ),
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
}

class _Body extends StatelessWidget {
  const _Body({
    required this.data,
    required this.onTab,
    required this.onNextTime,
  });

  final ProjectDoneData data;
  final ValueChanged<int> onTab;
  final VoidCallback onNextTime;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final view = ProjectDoneView.of(data);
    final gap = SizedBox(height: a.of(AuroraSpacing.space9));
    final tight = SizedBox(height: a.of(AuroraSpacing.space3));
    final id = data.project.id;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AuroraRevealItem(
          index: 0,
          child: ProjectDetailHeader(eyebrow: view.eyebrow, name: view.name),
        ),
        gap,
        AuroraRevealItem(
          index: 1,
          child: ProjectDoneBanner(title: view.bannerTitle),
        ),
        gap,
        ProjectSegmentedControl(
          labels: [view.photosLabel, 'Budget', 'Phases', 'Notes'],
          selected: 0,
          onChanged: onTab,
          segmentHeight: AuroraProjectSizes.segmentHeightSm,
        ),
        if (data.pair != null) ...[tight, _Pair(data: data)],
        gap,
        AuroraRevealItem(
          index: 3,
          child: ProjectDoneStats(stats: view.stats),
        ),
        gap,
        AuroraRevealItem(
          index: 4,
          child: ProjectDoneMoney(
            rows: view.money,
            onFullBudget: () => context.push(ProjectRoutes.budget(id)),
          ),
        ),
        if (view.workers.isNotEmpty) ...[
          gap,
          ProjectDoneWorkers(workers: view.workers),
        ],
        gap,
        AuroraRevealItem(
          index: 5,
          child: ProjectDoneNextTime(note: view.nextTime, onTap: onNextTime),
        ),
      ],
    );
  }
}

class _Pair extends StatelessWidget {
  const _Pair({required this.data});

  final ProjectDoneData data;

  @override
  Widget build(BuildContext context) {
    final pair = data.pair!;
    final p = data.project;
    final start = p.actualStartDate ?? p.plannedStartDate ?? p.createdAt;
    return ProjectDonePair(
      beforeUrl: pair.before.signedUrl,
      afterUrl: pair.after.signedUrl,
      beforeKey: pair.before.storagePath,
      afterKey: pair.after.storagePath,
      beforeLabel: _label('BEFORE', pair.before, start),
      afterLabel: _label('AFTER', pair.after, start),
      onTap: () => context.push(
        pair.pairId == null
            ? ProjectRoutes.photos(p.id)
            : ProjectRoutes.pairDetail(p.id, pair.pairId!),
      ),
    );
  }

  static String _label(String word, ProjectPhoto photo, DateTime start) {
    final day = ProjectPlanService.dayNumber(start, photo.date);
    return '$word · DAY ${day < 1 ? 1 : day}';
  }
}
