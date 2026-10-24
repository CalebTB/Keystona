import 'package:flutter/material.dart';

import '../../../core/theme/aurora_projects_budget.dart';
import '../../../core/theme/aurora_radius.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/widgets/loading_skeleton_card.dart';

/// Shimmer skeleton of the budget overview: title, total, bar, chart and
/// five category rows, in the same order and proportions as the real screen.
class BudgetSkeleton extends StatelessWidget {
  const BudgetSkeleton({super.key});

  /// Number of category rows drawn.
  static const int _rows = 5;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final gap = SizedBox(height: a.of(AuroraSpacing.space7));
    return ExcludeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FractionallySizedBox(
            widthFactor: 0.45,
            alignment: Alignment.centerLeft,
            child: LoadingSkeletonCard(
              height: a.of(AuroraSpacing.space9),
              borderRadius: AuroraRadius.sm,
            ),
          ),
          SizedBox(height: a.of(AuroraSpacing.space8)),
          FractionallySizedBox(
            widthFactor: 0.7,
            alignment: Alignment.centerLeft,
            child: LoadingSkeletonCard(
              height: a.of(AuroraSpacing.space10),
              borderRadius: AuroraRadius.sm,
            ),
          ),
          SizedBox(height: a.of(AuroraSpacing.space5)),
          LoadingSkeletonCard(
            height: a.of(AuroraBudgetSizes.barHeightHero),
            borderRadius: AuroraRadius.full,
          ),
          gap,
          LoadingSkeletonCard(height: a.of(AuroraBudgetSizes.chartHeight)),
          gap,
          for (var i = 0; i < _rows; i++) ...[
            LoadingSkeletonCard(
              height: a.of(AuroraBudgetSizes.rowMinHeight),
              borderRadius: AuroraRadius.lg,
            ),
            SizedBox(height: a.of(AuroraSpacing.space3)),
          ],
        ],
      ),
    );
  }
}
