import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/widgets/aurora/aurora_arch_refresh.dart';
import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_motion.dart';
import '../../../core/theme/aurora_projects_shell.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/widgets/aurora/aurora_reveal.dart';
import '../../../core/widgets/aurora/aurora_sheet.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/offline_banner.dart';
import '../../../core/widgets/offline_copy.dart';
import '../../../core/widgets/snackbar_service.dart';
import '../../../core/widgets/upgrade_sheet.dart';
import '../../../services/providers/service_providers.dart';
import '../models/project_overview.dart';
import '../presenters/project_next_step_flow.dart';
import '../presenters/project_routes.dart';
import '../presenters/projects_list_view.dart';
import '../projects_copy.dart';
import '../providers/project_next_steps_provider.dart';
import '../providers/projects_provider.dart';
import '../services/project_limit.dart';
import '../widgets/projects_empty_view.dart';
import '../widgets/projects_finished_links.dart';
import '../widgets/projects_header.dart';
import '../widgets/projects_in_progress_section.dart';
import '../widgets/projects_later_section.dart';
import '../widgets/projects_next_step_card.dart';
import '../widgets/projects_no_match.dart';
import '../widgets/projects_search_field.dart';
import '../widgets/projects_skeleton.dart';

/// Projects tab: what is moving, what is waiting, what is finished.
class ProjectsScreen extends ConsumerStatefulWidget {
  const ProjectsScreen({super.key});

  @override
  ConsumerState<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends ConsumerState<ProjectsScreen> {
  final _search = TextEditingController();
  Timer? _debounce;
  String _query = '';
  ProjectSort _sort = ProjectSort.needsLook;

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _onQuery(String value) {
    _debounce?.cancel();
    _debounce = Timer(AuroraMotion.searchDebounce, () {
      if (mounted) setState(() => _query = value);
    });
  }

  Future<void> _pickSort() async {
    final index = await AuroraSheet.actionSheet(
      context,
      title: ProjectsCopy.sortTitle,
      actions: [
        for (final s in ProjectSort.values)
          AuroraSheetAction(label: ProjectsInProgressSection.sortLabel(s)),
      ],
    );
    if (index != null && mounted) {
      setState(() => _sort = ProjectSort.values[index]);
    }
  }

  /// Opens the new project sheet, or the upgrade sheet at the free limit.
  Future<void> _newProject(int count, {String? type}) async {
    if (!(ref.read(isOnlineProvider).value ?? true)) {
      SnackbarService.showWarning(context, ProjectsCopy.needsConnection);
      return;
    }
    final premium = ref.read(isPremiumProvider);
    if (ProjectLimit.isReached(count: count, isPremium: premium)) {
      await UpgradeSheet.show(context, config: ProjectsCopy.limitSheet);
      return;
    }
    if (!mounted) return;
    await context.push(AppRoutes.projectsCreate, extra: type);
  }

  void _open(List<ProjectOverview> all, String id) {
    final done = all.any((o) => o.id == id && o.project.status == 'completed');
    context.push(ProjectRoutes.open(id, finished: done));
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(projectsProvider);
    final premium = ref.watch(isPremiumProvider);
    ref.watch(isOnlineProvider);
    final a = context.aurora;
    final all = async.value;
    return Scaffold(
      backgroundColor: AuroraColors.paper,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const OfflineBanner(detail: OfflineCopy.projects),
            Expanded(
              child: SafeArea(
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    AuroraArchRefresh(
                      onRefresh: () =>
                          ref.read(projectsProvider.notifier).refresh(),
                    ),
                    if (all == null && async.hasError)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: ErrorView(
                          message: ProjectsCopy.loadError,
                          onRetry: () => ref.invalidate(projectsProvider),
                        ),
                      )
                    else
                      SliverToBoxAdapter(
                        child: Center(
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              maxWidth: a.contentMaxWidth,
                            ),
                            child: Padding(
                              padding: EdgeInsets.fromLTRB(
                                a.of(AuroraSpacing.screenPadH),
                                a.of(AuroraProjectSizes.pageTop),
                                a.of(AuroraSpacing.screenPadH),
                                a.of(AuroraProjectSizes.pageBottom),
                              ),
                              child: AuroraSkeletonSwitcher(
                                loading: all == null,
                                skeleton: const ProjectsSkeleton(),
                                child: all == null
                                    ? const SizedBox.shrink()
                                    : _Content(
                                        all: all,
                                        premium: premium,
                                        query: _query,
                                        sort: _sort,
                                        search: _search,
                                        onQuery: _onQuery,
                                        onSort: _pickSort,
                                        onNew: (type) =>
                                            _newProject(all.length, type: type),
                                        onOpen: (id) => _open(all, id),
                                      ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Content extends ConsumerWidget {
  const _Content({
    required this.all,
    required this.premium,
    required this.query,
    required this.sort,
    required this.search,
    required this.onQuery,
    required this.onSort,
    required this.onNew,
    required this.onOpen,
  });

  final List<ProjectOverview> all;
  final bool premium;
  final String query;
  final ProjectSort sort;
  final TextEditingController search;
  final ValueChanged<String> onQuery;
  final VoidCallback onSort;
  final void Function(String? type) onNew;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = context.aurora;
    final view = ProjectsListView.build(
      all,
      today: DateTime.now(),
      sort: sort,
      query: query,
    );
    if (!view.hasAny) {
      return ProjectsEmptyView(
        onNew: () => onNew(null),
        onPickType: onNew,
        showPlanNote: !premium,
      );
    }
    final gap = SizedBox(height: a.of(AuroraSpacing.space8));
    final steps = ref.watch(projectNextStepsProvider).value ?? const [];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AuroraRevealItem(
          index: 0,
          child: ProjectsHeader(
            eyebrow: view.eyebrow,
            subtitle: view.subtitle,
            onAdd: () => onNew(null),
          ),
        ),
        if (view.showSearch || query.isNotEmpty) ...[
          gap,
          AuroraRevealItem(
            index: 1,
            child: ProjectsSearchField(controller: search, onChanged: onQuery),
          ),
        ],
        if (steps.isNotEmpty && query.isEmpty) ...[
          gap,
          AuroraRevealItem(
            index: 2,
            child: _NextStep(entries: steps, onOpen: onOpen),
          ),
        ],
        if (view.inProgress.isNotEmpty) ...[
          gap,
          AuroraRevealItem(
            index: 3,
            child: ProjectsInProgressSection(
              cards: view.inProgress,
              sort: sort,
              onSort: onSort,
              onOpen: onOpen,
            ),
          ),
        ],
        if (view.later.isNotEmpty) ...[
          gap,
          AuroraRevealItem(
            index: 4,
            child: ProjectsLaterSection(rows: view.later, onOpen: onOpen),
          ),
        ],
        if (view.matchCount == 0) const ProjectsNoMatch(),
        if (view.finishedCount > 0) ...[
          gap,
          ProjectsFinishedLinks(
            completedThisYear: view.completedThisYear,
            completedThisYearSpent: view.completedThisYearSpent,
            finishedCount: view.finishedCount,
            finishedNames: view.finishedNames,
            onOpen: () => context.push(AppRoutes.projectsFinished),
          ),
        ],
      ],
    );
  }
}

class _NextStep extends ConsumerWidget {
  const _NextStep({required this.entries, required this.onOpen});

  final List<NextStepEntry> entries;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entry = entries.first;
    final flow = ProjectNextStepFlow(context: context, ref: ref, entry: entry);
    return ProjectsNextStepCard(
      projectName: entry.step.projectName,
      title: entry.step.title,
      detail: entry.step.detail,
      primaryLabel: flow.primaryLabel,
      onPrimary: () => flow.primary(onOpen),
      onSnooze: flow.snooze,
      moreCount: entries.length - 1,
      onMore: () => context.push(AppRoutes.projectsNextSteps),
    );
  }
}
