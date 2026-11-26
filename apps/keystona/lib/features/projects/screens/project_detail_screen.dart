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
import '../models/project_step.dart';
import '../presenters/project_detail_view.dart';
import '../presenters/project_lifecycle_flow.dart';
import '../presenters/project_routes.dart';
import '../projects_copy.dart';
import '../providers/project_actions_provider.dart';
import '../providers/project_detail_data_provider.dart';
import '../providers/project_detail_provider.dart';
import '../providers/project_step_actions_provider.dart';
import '../services/project_status_service.dart';
import '../widgets/project_detail_cover.dart';
import '../widgets/project_detail_header.dart';
import '../widgets/project_detail_skeleton.dart';
import '../widgets/project_detail_tabs.dart';
import '../widgets/project_more_section.dart';
import '../widgets/project_next_step_row.dart';
import '../widgets/project_summary_card.dart';
import '../widgets/project_top_bar.dart';
import 'project_done_screen.dart';

/// One project: where it stands, what it has cost, what to do next, and the
/// phases, budget, photos, contractors, notes and documents behind it. A
/// finished project shows [ProjectDoneScreen] instead.
class ProjectDetailScreen extends ConsumerStatefulWidget {
  const ProjectDetailScreen({super.key, required this.projectId});

  final String projectId;

  @override
  ConsumerState<ProjectDetailScreen> createState() =>
      _ProjectDetailScreenState();
}

class _ProjectDetailScreenState extends ConsumerState<ProjectDetailScreen> {
  /// Step keys ticked off on screen, before the write comes back.
  /// Steps ticked on this screen. The refresh that follows drops a done step
  /// from the data, so the row keeps showing it (struck through, DONE) from
  /// here until Undo or leaving the screen.
  final _doneSteps = <String, NextStep>{};

  /// The finish offer is made once per visit.
  bool _offered = false;

  @override
  void initState() {
    super.initState();
    ref.listenManual<AsyncValue<ProjectDetailData>>(
      projectDetailDataProvider(widget.projectId),
      (_, next) => _maybeOfferFinish(next.value),
      fireImmediately: true,
    );
  }

  void _maybeOfferFinish(ProjectDetailData? data) {
    if (_offered || data == null) return;
    if (data.project.status != 'in_progress') return;
    if (!ProjectStatusService.canOfferFinish(data.project, data.phases)) return;
    _offered = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ProjectLifecycleFlow(
        context: context,
        ref: ref,
        project: data.project,
        phases: data.phases,
      ).finish();
    });
  }

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.projects);
    }
  }

  Future<void> _toggleStep(NextStep step) async {
    final id = step.stepId;
    if (id == null) {
      context.push(ProjectRoutes.phases(widget.projectId));
      return;
    }
    if (!(ref.read(isOnlineProvider).value ?? true)) {
      SnackbarService.showWarning(context, ProjectsCopy.needsConnection);
      return;
    }
    final actions = ref.read(projectStepActionsProvider);
    final nowDone = !_doneSteps.containsKey(step.key);
    setState(() {
      if (nowDone) {
        _doneSteps[step.key] = step;
      } else {
        _doneSteps.remove(step.key);
      }
    });
    try {
      await actions.setDone(step, nowDone);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        if (nowDone) {
          _doneSteps.remove(step.key);
        } else {
          _doneSteps[step.key] = step;
        }
      });
      SnackbarService.showError(context, ProjectsCopy.stepFailed);
      return;
    }
    if (!mounted || !nowDone) return;
    SnackbarService.showUndo(
      context,
      message: ProjectsCopy.stepMarkedDone(step.title),
      onUndo: () async {
        if (mounted) setState(() => _doneSteps.remove(step.key));
        try {
          await actions.setDone(step, false);
        } catch (_) {
          // note: a failed undo leaves the step done; untick it again.
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Watched so the actions provider lives while this screen is open.
    ref.watch(projectActionsProvider);
    ref.watch(isOnlineProvider);
    final async = ref.watch(projectDetailDataProvider(widget.projectId));
    final data = async.value;
    if (data != null && data.project.status == 'completed') {
      return ProjectDoneScreen(projectId: widget.projectId);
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
                child: _ErrorBody(
                  error: async.error,
                  onRetry: () => ref.invalidate(
                    projectDetailDataProvider(widget.projectId),
                  ),
                  onBack: _back,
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
                              if (data != null)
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
                          ),
                          AuroraSkeletonSwitcher(
                            loading: data == null,
                            skeleton: const ProjectDetailSkeleton(),
                            child: data == null
                                ? const SizedBox.shrink()
                                : _Body(
                                    data: data,
                                    doneSteps: _doneSteps,
                                    onToggleStep: _toggleStep,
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
    required this.doneSteps,
    required this.onToggleStep,
  });

  final ProjectDetailData data;
  final Map<String, NextStep> doneSteps;
  final ValueChanged<NextStep> onToggleStep;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final today = DateTime.now();
    final view = ProjectDetailView.of(data, today);
    final step = doneSteps.values.lastOrNull ?? data.nextStep;
    final gap = SizedBox(height: a.of(AuroraProjectSizes.blockGap));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AuroraRevealItem(
          index: 0,
          child: ProjectDetailHeader(
            eyebrow: view.eyebrow,
            name: view.name,
            meta: view.meta,
          ),
        ),
        gap,
        AuroraRevealItem(
          index: 1,
          child: ProjectDetailCover(
            imageUrl: data.coverUrl,
            cacheKey: data.project.coverPhotoPath,
            onAddPhoto: () =>
                context.push(ProjectRoutes.photos(data.project.id)),
          ),
        ),
        if (view.hasSummary) ...[
          gap,
          AuroraRevealItem(index: 2, child: ProjectSummaryCard(view: view)),
        ],
        if (step != null) ...[
          gap,
          ProjectNextStepRow(
            view: NextStepView.of(step, today),
            done: doneSteps.containsKey(step.key),
            onToggle: () => onToggleStep(step),
            onTap: () => context.push(ProjectRoutes.phases(data.project.id)),
          ),
        ],
        gap,
        AuroraRevealItem(
          index: 4,
          child: ProjectDetailTabs(
            project: data.project,
            phaseCount: data.phaseCount,
            photoCount: data.photoCount,
          ),
        ),
        gap,
        AuroraRevealItem(
          index: 5,
          child: ProjectMoreSection(project: data.project),
        ),
      ],
    );
  }
}

class _ErrorBody extends StatelessWidget {
  const _ErrorBody({
    required this.error,
    required this.onRetry,
    required this.onBack,
  });

  final Object? error;
  final VoidCallback onRetry;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    if (error is ProjectNotFoundException) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: EdgeInsets.all(
              context.aurora.of(AuroraSpacing.screenPadH),
            ),
            child: ProjectTopBar(
              backLabel: ProjectsCopy.backToProjects,
              onBack: onBack,
            ),
          ),
          const ErrorView(
            title: ProjectsCopy.notFoundTitle,
            message: ProjectsCopy.notFoundBody,
          ),
        ],
      );
    }
    return ErrorView(message: ProjectsCopy.detailError, onRetry: onRetry);
  }
}
