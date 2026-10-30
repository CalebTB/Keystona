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
import '../../services/home_score_service.dart';
import 'home_rings_painter.dart';

/// The coral Home Health card: rings, score (or the dash), trend, the three
/// pillars, and the "Your home" row. The card never changes color; urgency
/// comes from the content around it.
class HomeHero extends StatelessWidget {
  const HomeHero({
    super.key,
    required this.score,
    required this.rings,
    required this.eyebrow,
    required this.homeSuffix,
    required this.onOpenHealth,
    required this.onOpenHome,
    this.aging = 0,
    this.showAddMore = false,
  });

  final ScoreDisplay score;

  /// Ring fills, outer to inner (`HomeScoreService.ringFractions`).
  final List<double> rings;

  /// "HOME HEALTH · 1428 ELM HOLLOW".
  final String eyebrow;

  /// "· 5 systems · 5 appliances".
  final String homeSuffix;

  /// Systems and appliances in the aging band; the chip hides at 0.
  final int aging;

  /// "+ ADD MORE" instead of the aging chip (setup states).
  final bool showAddMore;
  final VoidCallback onOpenHealth;
  final VoidCallback onOpenHome;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return ClipRRect(
      borderRadius: AuroraRadius.xxl,
      child: DecoratedBox(
        decoration: const BoxDecoration(color: AuroraColors.coral),
        child: Stack(
          children: [
            Positioned(
              top: -a.of(AuroraSizes.heroSunOffset),
              right: -a.of(AuroraSizes.heroSunOffset),
              child: ExcludeSemantics(
                child: Container(
                  width: a.of(AuroraSizes.heroSun),
                  height: a.of(AuroraSizes.heroSun),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AuroraColors.heroSun,
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(
                left: a.of(AuroraSpacing.space7),
                right: a.of(AuroraSpacing.space7),
                top: a.of(AuroraHomeTabSizes.heroPadTop),
                bottom: a.of(AuroraHomeTabSizes.heroPadBottom),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _ScoreRow(
                    score: score,
                    rings: rings,
                    eyebrow: eyebrow,
                    onTap: onOpenHealth,
                  ),
                  SizedBox(height: a.of(AuroraHomeTabSizes.heroGap)),
                  _HomeRow(
                    suffix: homeSuffix,
                    aging: aging,
                    showAddMore: showAddMore,
                    onTap: onOpenHome,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScoreRow extends StatelessWidget {
  const _ScoreRow({
    required this.score,
    required this.rings,
    required this.eyebrow,
    required this.onTap,
  });

  final ScoreDisplay score;
  final List<double> rings;
  final String eyebrow;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final ring = a.of(AuroraSizes.scoreRing);
    final trend = score.trendLabel ?? score.caption;
    return AuroraPressable(
      onTap: onTap,
      semanticLabel: score.semanticLabel,
      child: Row(
        children: [
          ExcludeSemantics(
            child: CustomPaint(
              size: Size.square(ring),
              painter: HomeRingsPainter(fractions: rings),
            ),
          ),
          SizedBox(width: a.of(AuroraHomeTabSizes.heroRowGap)),
          Expanded(
            child: ExcludeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    eyebrow,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AuroraHomeTabType.heroEyebrow,
                  ),
                  SizedBox(height: a.of(AuroraHomeTabSizes.heroTextGap)),
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.end,
                    spacing: a.of(AuroraHomeTabSizes.heroNumberGap),
                    children: [
                      Text(
                        score.number?.toString() ?? '—',
                        style: AuroraType.scoreNumber,
                      ),
                      if (trend != null)
                        Text(trend, style: AuroraHomeTabType.heroTrend),
                    ],
                  ),
                  SizedBox(height: a.of(AuroraHomeTabSizes.heroTextGap)),
                  Text(score.pillars, style: AuroraHomeTabType.heroPillars),
                ],
              ),
            ),
          ),
          SizedBox(width: a.of(AuroraSpacing.space3)),
          Icon(
            Icons.chevron_right_rounded,
            size: a.of(AuroraHomeTabSizes.heroChevron),
            color: AuroraHomeTabColors.onCoralChevron,
          ),
        ],
      ),
    );
  }
}

class _HomeRow extends StatelessWidget {
  const _HomeRow({
    required this.suffix,
    required this.aging,
    required this.showAddMore,
    required this.onTap,
  });

  final String suffix;
  final int aging;
  final bool showAddMore;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return AuroraPressable(
      onTap: onTap,
      semanticLabel: '${HomeCopy.yourHome} $suffix',
      child: Container(
        constraints: BoxConstraints(
          minHeight: a.minControl(AuroraSizes.minTouch),
        ),
        decoration: const BoxDecoration(
          border: Border(
            top: BorderSide(
              color: AuroraHomeTabColors.onCoralDivider,
              width: AuroraBorders.hairline,
            ),
          ),
        ),
        child: ExcludeSemantics(
          child: Row(
            children: [
              Icon(
                Icons.home_outlined,
                size: a.of(AuroraHomeTabSizes.homeRowIcon),
                color: AuroraColors.paper,
              ),
              SizedBox(width: a.of(AuroraHomeTabSizes.homeRowGap)),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    text: HomeCopy.yourHome,
                    style: AuroraHomeTabType.homeRow,
                    children: [
                      TextSpan(
                        text: ' $suffix',
                        style: AuroraHomeTabType.homeRow.copyWith(
                          fontWeight: FontWeight.w500,
                          color: AuroraHomeTabColors.onCoralEyebrow,
                        ),
                      ),
                    ],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (showAddMore)
                Text(HomeCopy.addMore, style: AuroraHomeTabType.heroChip)
              else if (aging > 0)
                _AgingChip(count: aging),
              SizedBox(width: a.of(AuroraHomeTabSizes.homeRowGap)),
              Icon(
                Icons.chevron_right_rounded,
                size: a.of(AuroraHomeTabSizes.homeRowChevron),
                color: AuroraHomeTabColors.onCoralChevron,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AgingChip extends StatelessWidget {
  const _AgingChip({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: a.of(AuroraHomeTabSizes.agingDot),
          height: a.of(AuroraHomeTabSizes.agingDot),
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: AuroraColors.yellow,
          ),
        ),
        SizedBox(width: a.of(AuroraHomeTabSizes.agingGap)),
        Text('$count AGING', style: AuroraHomeTabType.heroChip),
      ],
    );
  }
}
