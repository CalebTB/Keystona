import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_home_tab_a.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../home_copy.dart';
import '../../models/home_snapshot.dart';

/// Insight cards: mono eyebrow with a status dot, title, detail, chevron.
class InsightsList extends StatelessWidget {
  const InsightsList({
    super.key,
    required this.insights,
    required this.onInsight,
  });

  final List<HomeInsight> insights;
  final ValueChanged<HomeInsight> onInsight;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    if (insights.isEmpty) {
      return Text(HomeCopy.insightsEmpty, style: AuroraHomeTabType.note);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final i in insights) ...[
          _InsightCard(insight: i, onTap: () => onInsight(i)),
          SizedBox(height: a.of(AuroraHomeTabSizes.rowGap)),
        ],
      ],
    );
  }
}

class _InsightCard extends StatelessWidget {
  const _InsightCard({required this.insight, required this.onTap});

  final HomeInsight insight;
  final VoidCallback onTap;

  /// Dot color by kind: coral = act now, amber = soon, lime = win.
  Color get _dot => switch (insight.kind) {
    HomeInsightKind.emergency => AuroraColors.coral,
    HomeInsightKind.celebration => AuroraColors.olive,
    HomeInsightKind.lifespan ||
    HomeInsightKind.warranty ||
    HomeInsightKind.documents ||
    HomeInsightKind.paused => AuroraColors.amberDot,
    HomeInsightKind.seasonal => AuroraColors.cobalt,
  };

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return AuroraPressable(
      onTap: onTap,
      semanticLabel: '${insight.eyebrow}. ${insight.title}. ${insight.detail}',
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: a.of(AuroraSpacing.space6),
          vertical: a.of(AuroraSpacing.space5),
        ),
        decoration: BoxDecoration(
          borderRadius: AuroraRadius.lg,
          border: Border.all(
            color: AuroraColors.inkBorder,
            width: AuroraBorders.regular,
          ),
        ),
        child: ExcludeSemantics(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: a.of(AuroraSizes.sectionDot),
                          height: a.of(AuroraSizes.sectionDot),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: _dot,
                          ),
                        ),
                        SizedBox(width: a.of(AuroraSpacing.space2)),
                        Flexible(
                          child: Text(
                            insight.eyebrow,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AuroraType.sectionTitle,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: a.of(AuroraHomeTabSizes.insightGap)),
                    Text(insight.title, style: AuroraHomeTabType.insightTitle),
                    SizedBox(height: a.of(AuroraHomeTabSizes.insightGap)),
                    Text(insight.detail, style: AuroraHomeTabType.detail),
                  ],
                ),
              ),
              SizedBox(width: a.of(AuroraSpacing.space3)),
              Icon(
                Icons.chevron_right_rounded,
                size: a.of(AuroraIconSizes.sm),
                color: AuroraColors.inkSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
