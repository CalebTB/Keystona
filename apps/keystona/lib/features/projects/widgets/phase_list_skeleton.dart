import 'package:flutter/material.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_projects_phases.dart';
import '../../../core/theme/aurora_radius.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_sizes.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/widgets/loading_skeleton_card.dart';

/// What PhasesEditor shows while loading: the overview card and a grouped list
/// of rows (mark, name, dates, bar) in the real layout.
class PhaseListSkeleton extends StatelessWidget {
  const PhaseListSkeleton({super.key, this.showSummary = true});

  /// False for the ProjectDetail panel, which has no overview card.
  final bool showSummary;

  /// Rows drawn while loading.
  static const int rows = 4;

  /// Widths of the placeholder lines, as fractions of the row text column.
  static const double nameFraction = 0.55;
  static const double datesFraction = 0.4;
  static const double barFraction = 0.7;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showSummary) ...[
          LoadingSkeletonCard(height: a.of(AuroraPhaseSizes.summarySkeleton)),
          SizedBox(height: a.of(AuroraSpacing.space8)),
        ],
        Container(
          decoration: BoxDecoration(
            borderRadius: AuroraRadius.xl,
            border: Border.all(color: AuroraColors.inkBorder, width: AuroraBorders.regular),
          ),
          child: Column(
            children: [
              for (var i = 0; i < rows; i++) ...[
                if (i > 0)
                  const Divider(
                    height: AuroraBorders.hairline,
                    thickness: AuroraBorders.hairline,
                    color: AuroraColors.inkBorder,
                  ),
                const _SkeletonRow(),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _SkeletonRow extends StatelessWidget {
  const _SkeletonRow();

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Padding(
      padding: a.all(AuroraSpacing.space6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LoadingSkeletonCard(
            height: a.of(AuroraPhaseSizes.mark),
            width: a.of(AuroraPhaseSizes.mark),
            borderRadius: AuroraRadius.full,
          ),
          SizedBox(width: a.of(AuroraSpacing.space5)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FractionallySizedBox(
                  widthFactor: PhaseListSkeleton.nameFraction,
                  child: LoadingSkeletonCard(
                    height: a.of(AuroraSpacing.space7),
                    borderRadius: AuroraRadius.xs,
                  ),
                ),
                SizedBox(height: a.of(AuroraSpacing.space3)),
                FractionallySizedBox(
                  widthFactor: PhaseListSkeleton.datesFraction,
                  child: LoadingSkeletonCard(
                    height: a.of(AuroraSpacing.space4),
                    borderRadius: AuroraRadius.xs,
                  ),
                ),
                SizedBox(height: a.of(AuroraSpacing.space3)),
                FractionallySizedBox(
                  widthFactor: PhaseListSkeleton.barFraction,
                  child: LoadingSkeletonCard(
                    height: a.of(AuroraPhaseSizes.barHeight),
                    borderRadius: AuroraRadius.bar,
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
