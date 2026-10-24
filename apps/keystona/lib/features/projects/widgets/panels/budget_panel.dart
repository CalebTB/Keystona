import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../../../core/widgets/loading_skeleton_card.dart';
import '../../budget_copy.dart';
import '../../models/project.dart';
import '../../providers/budget_data.dart';
import '../../providers/project_budget_provider.dart';
import '../budget/budget_paths.dart';
import 'budget_panel_row.dart';

/// Budget section of ProjectDetail: the category rows and a link to the full
/// budget.
class BudgetPanel extends ConsumerWidget {
  const BudgetPanel({super.key, required this.project});

  final Project project;

  /// Rows drawn while the budget loads.
  static const int _skeletonRows = 3;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = context.aurora;
    final async = ref.watch(projectBudgetProvider(project.id));
    final data = async.value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (data == null && async.hasError)
          _Retry(
            onRetry: () => ref.invalidate(projectBudgetProvider(project.id)),
          )
        else if (data == null)
          for (var i = 0; i < _skeletonRows; i++) ...[
            LoadingSkeletonCard(height: a.of(AuroraSizes.actionRow)),
            SizedBox(height: a.of(AuroraSpacing.space3)),
          ]
        else
          _Rows(data: data, projectId: project.id),
        SizedBox(height: a.of(AuroraSpacing.space3)),
        AuroraPressable(
          onTap: () => context.push(BudgetPaths.overview(project.id)),
          semanticLabel: BudgetCopy.openFullBudget,
          enforceTouchTarget: true,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  BudgetCopy.openFullBudget,
                  style: AuroraType.button.copyWith(color: AuroraColors.cobalt),
                ),
              ),
              Icon(
                CupertinoIcons.chevron_forward,
                size: a.of(AuroraIconSizes.sm),
                color: AuroraColors.cobalt,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Rows extends StatelessWidget {
  const _Rows({required this.data, required this.projectId});

  final BudgetData data;
  final String projectId;

  @override
  Widget build(BuildContext context) {
    final lines = data.summary.categories;
    if (lines.isEmpty) {
      return Text(
        BudgetCopy.panelEmpty,
        style: AuroraType.bodyLg.copyWith(color: AuroraColors.inkBody),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final line in lines)
          BudgetPanelRow(
            line: line,
            onTap: () => context.push(
              BudgetPaths.category(projectId, line.category),
            ),
          ),
      ],
    );
  }
}

class _Retry extends StatelessWidget {
  const _Retry({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return AuroraPressable(
      onTap: onRetry,
      semanticLabel: BudgetCopy.loadFailed,
      enforceTouchTarget: true,
      child: Container(
        padding: a.all(AuroraSpacing.space6),
        decoration: BoxDecoration(
          borderRadius: AuroraRadius.xl,
          border: Border.all(
            color: AuroraColors.inkBorder,
            width: AuroraBorders.regular,
          ),
        ),
        child: Text(BudgetCopy.loadFailed, style: AuroraType.body),
      ),
    );
  }
}
