import 'package:flutter/cupertino.dart';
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
import '../../../core/widgets/snackbar_service.dart';
import '../../emergency/services/call_launcher.dart';
import '../presenters/project_routes.dart';
import '../projects_copy.dart';
import '../providers/project_next_steps_provider.dart';
import '../providers/projects_provider.dart';
import '../services/project_plan_service.dart';
import '../services/project_status_service.dart';
import '../widgets/project_detail_header.dart';
import '../widgets/project_detail_skeleton.dart';
import '../widgets/project_group_card.dart';
import '../widgets/project_step_list_row.dart';
import '../widgets/project_top_bar.dart';
import 'package:flutter/material.dart' show Scaffold;

/// Every open next step across the projects, most urgent first (the
/// "3 more steps across your projects" link).
class ProjectNextStepsScreen extends ConsumerWidget {
  const ProjectNextStepsScreen({super.key});

  void _back(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.projects);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(projectNextStepsProvider);
    final entries = async.value;
    final a = context.aurora;
    return Scaffold(
      backgroundColor: AuroraColors.paper,
      body: SafeArea(
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            AuroraArchRefresh(
              onRefresh: () async {
                ref.invalidate(projectsProvider);
                await ref.read(projectNextStepsProvider.future);
              },
            ),
            if (entries == null && async.hasError)
              SliverFillRemaining(
                hasScrollBody: false,
                child: ErrorView(
                  message: ProjectsCopy.loadError,
                  onRetry: () => ref.invalidate(projectNextStepsProvider),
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
                            eyebrow: ProjectsCopy.nextStepsEyebrow,
                            name: ProjectsCopy.nextStepsTitle,
                          ),
                          SizedBox(height: a.of(AuroraSpacing.space8)),
                          AuroraSkeletonSwitcher(
                            loading: entries == null,
                            skeleton: const ProjectDetailSkeleton(),
                            child: entries == null
                                ? const SizedBox.shrink()
                                : AuroraRevealItem(
                                    index: 0,
                                    child: entries.isEmpty
                                        ? const EmptyState(
                                            icon: CupertinoIcons
                                                .checkmark_alt_circle,
                                            title: ProjectsCopy.nextStepsEmpty,
                                            subtitle: ProjectsCopy
                                                .nextStepsEmptyBody,
                                          )
                                        : ProjectGroupCard(
                                            children: [
                                              for (final e in entries)
                                                _Row(entry: e),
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
  const _Row({required this.entry});

  final NextStepEntry entry;

  @override
  Widget build(BuildContext context) {
    final step = entry.step;
    final due = step.dueDate;
    final days = due == null
        ? null
        : ProjectPlanService.daysBetween(DateTime.now(), due);
    final call = entry.call;
    return ProjectStepListRow(
      title: step.title,
      meta: [
        step.projectName.toUpperCase(),
        ?step.detail?.toUpperCase(),
      ].join(' · '),
      pill: days == null
          ? null
          : days < 0
          ? '${-days} ${days == -1 ? 'DAY' : 'DAYS'} LATE'
          : days == 0
          ? 'TODAY'
          : '$days ${days == 1 ? 'DAY' : 'DAYS'}',
      pillTone: days != null && days < 0
          ? StatusTone.coral
          : StatusTone.neutral,
      onTap: () => context.push(ProjectRoutes.detail(step.projectId)),
      callLabel: call == null ? null : ProjectsCopy.callLabel(call.name),
      onCall: call == null
          ? null
          : () async {
              final ok = await CallLauncher.dial(call.phone);
              if (!ok && context.mounted) {
                SnackbarService.showError(context, ProjectsCopy.dialFailed);
              }
            },
    );
  }
}
