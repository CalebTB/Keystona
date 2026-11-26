import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show Scaffold;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/widgets/aurora/aurora_arch_refresh.dart';
import '../../../core/widgets/aurora/aurora_reveal.dart';
import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_projects_shell.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_view.dart';
import '../models/project_overview.dart';
import '../presenters/project_money.dart';
import '../presenters/project_routes.dart';
import '../projects_copy.dart';
import '../providers/projects_provider.dart';
import '../widgets/project_detail_header.dart';
import '../widgets/project_detail_skeleton.dart';
import '../widgets/project_group_card.dart';
import '../widgets/project_step_list_row.dart';
import '../widgets/project_top_bar.dart';

/// Every finished project, newest first (the "N projects completed" link).
class ProjectsFinishedScreen extends ConsumerWidget {
  const ProjectsFinishedScreen({super.key});

  void _back(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.projects);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(projectsProvider);
    final all = async.value;
    final finished = all == null
        ? null
        : ([
            for (final o in all)
              if (o.project.status == 'completed') o,
          ]..sort(
            (a, b) => (b.project.actualEndDate ?? b.project.updatedAt)
                .compareTo(a.project.actualEndDate ?? a.project.updatedAt),
          ));
    final a = context.aurora;
    return Scaffold(
      backgroundColor: AuroraColors.paper,
      body: SafeArea(
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            AuroraArchRefresh(
              onRefresh: () => ref.read(projectsProvider.notifier).refresh(),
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
                            onBack: () => _back(context),
                          ),
                          const ProjectDetailHeader(
                            eyebrow: ProjectsCopy.finishedListEyebrow,
                            name: ProjectsCopy.finishedWord,
                          ),
                          SizedBox(height: a.of(AuroraSpacing.space8)),
                          AuroraSkeletonSwitcher(
                            loading: finished == null,
                            skeleton: const ProjectDetailSkeleton(),
                            child: finished == null
                                ? const SizedBox.shrink()
                                : AuroraRevealItem(
                                    index: 0,
                                    child: finished.isEmpty
                                        ? const EmptyState(
                                            icon: CupertinoIcons
                                                .checkmark_alt_circle,
                                            title: ProjectsCopy.finishedEmpty,
                                            subtitle:
                                                ProjectsCopy.finishedEmptyBody,
                                          )
                                        : ProjectGroupCard(
                                            children: [
                                              for (final o in finished)
                                                _Row(overview: o),
                                            ],
                                          ),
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

class _Row extends StatelessWidget {
  const _Row({required this.overview});

  final ProjectOverview overview;

  @override
  Widget build(BuildContext context) {
    final p = overview.project;
    final end = p.actualEndDate ?? p.updatedAt;
    final spent = overview.budget?.spent ?? p.actualSpent;
    return ProjectStepListRow(
      title: p.name,
      meta: [
        'FINISHED ${ProjectMoney.shortDate(end).toUpperCase()} ${end.year}',
        '${ProjectMoney.whole(spent)} SPENT',
      ].join(' · '),
      onTap: () => context.push(ProjectRoutes.finished(p.id)),
    );
  }
}
