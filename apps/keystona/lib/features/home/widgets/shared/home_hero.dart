import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_motion.dart';
import '../../../../core/theme/aurora_home_tab_a.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_odometer.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../home_copy.dart';
import '../../services/home_score_service.dart';
import '../overdue/health_pip.dart';
import 'home_hero_motion.dart';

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
    this.dimMaintenance = false,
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

  /// The snapshot has overdue tasks: the Maintenance ring rests dimmed (A11).
  final bool dimMaintenance;
  final VoidCallback onOpenHealth;
  final VoidCallback onOpenHome;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return HomeHeroPulse(
      child: ClipRRect(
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
                      dimMaintenance: dimMaintenance,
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
      ),
    );
  }
}

class _ScoreRow extends StatelessWidget {
  const _ScoreRow({
    required this.score,
    required this.rings,
    required this.eyebrow,
    required this.dimMaintenance,
    required this.onTap,
  });

  final ScoreDisplay score;
  final List<double> rings;
  final String eyebrow;
  final bool dimMaintenance;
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
            child: HomeHeroRings(
              size: ring,
              fractions: rings,
              dimMaintenance: dimMaintenance,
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
                  _ScoreNumber(number: score.number, trend: trend),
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

/// The big score. It rolls like an odometer when the server's number changes
/// (C1) and a lime "+N" chip pops when it went up. The chip is an overlay on
/// the trend label's slot (the trend fades out under it), so nothing moves. It is the
/// target the completing task's pip flies to ([HealthPipTarget]). The dash
/// (no score yet) is plain text.
class _ScoreNumber extends StatefulWidget {
  const _ScoreNumber({required this.number, required this.trend});

  final int? number;
  final String? trend;

  @override
  State<_ScoreNumber> createState() => _ScoreNumberState();
}

class _ScoreNumberState extends State<_ScoreNumber>
    with SingleTickerProviderStateMixin {
  final GlobalKey _key = GlobalKey();
  late final AnimationController _chip;
  int _delta = 0;

  @override
  void initState() {
    super.initState();
    _chip = AnimationController(
      vsync: this,
      duration:
          AuroraMotionTasks.chipPop +
          AuroraMotionTasks.chipHold +
          AuroraMotionTasks.chipOut,
    );
    HealthPipTarget.register(_key);
  }

  @override
  void didUpdateWidget(_ScoreNumber old) {
    super.didUpdateWidget(old);
    final before = old.number;
    final after = widget.number;
    if (before == null || after == null || after <= before) return;
    _delta = after - before;
    _chip.forward(from: 0);
  }

  @override
  void dispose() {
    HealthPipTarget.unregister(_key);
    _chip.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final number = widget.number;
    final trend = widget.trend;
    final reduce = !AuroraMotion.of(context).animates();
    final total = _chip.duration!.inMilliseconds;
    double at(Duration d) => d.inMilliseconds / total;
    final popEnd = at(AuroraMotionTasks.chipPop);
    final outStart = at(AuroraMotionTasks.chipPop + AuroraMotionTasks.chipHold);
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.end,
      spacing: a.of(AuroraHomeTabSizes.heroNumberGap),
      children: [
        if (number == null)
          KeyedSubtree(
            key: _key,
            child: Text('—', style: AuroraType.scoreNumber),
          )
        else
          KeyedSubtree(
            key: _key,
            child: AuroraOdometer(value: number, style: AuroraType.scoreNumber),
          ),
        if (trend != null || number != null)
          AnimatedBuilder(
            animation: _chip,
            builder: (context, _) {
              final t = _chip.value;
              final playing = _chip.isAnimating && _delta != 0;
              final pop = !playing
                  ? 0.0
                  : reduce
                  ? (t / popEnd).clamp(0.0, 1.0)
                  : Interval(
                      0,
                      popEnd,
                      curve: AuroraMotion.overshoot,
                    ).transform(t);
              final out = !playing
                  ? 0.0
                  : Interval(outStart, 1, curve: AuroraMotion.inn).transform(t);
              final shown = (pop.clamp(0.0, 1.0)) * (1 - out);
              final trendOpacity = 1 - shown;
              final rise = reduce || !playing
                  ? 0.0
                  : (1 - pop) * AuroraMotionTasks.chipRise;
              // The chip overlays the trend's own slot; the slot keeps the
              // trend's size, so nothing around it moves.
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  Opacity(
                    opacity: trendOpacity,
                    child: trend == null
                        ? const SizedBox.shrink()
                        : Text(trend, style: AuroraHomeTabType.heroTrend),
                  ),
                  if (playing)
                    Positioned.fill(
                      child: IgnorePointer(
                        child: OverflowBox(
                          alignment: Alignment.centerLeft,
                          minWidth: 0,
                          maxWidth: double.infinity,
                          minHeight: 0,
                          maxHeight: double.infinity,
                          child: Opacity(
                            opacity: shown,
                            child: Transform.translate(
                              offset: Offset(0, a.of(rise)),
                              child: _DeltaChip(delta: _delta),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
      ],
    );
  }
}

class _DeltaChip extends StatelessWidget {
  const _DeltaChip({required this.delta});

  final int delta;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: a.of(AuroraSpacing.space3),
        vertical: a.of(AuroraSpacing.space1),
      ),
      decoration: const BoxDecoration(
        color: AuroraColors.lime,
        borderRadius: AuroraRadius.full,
      ),
      child: Text(
        '+$delta',
        style: AuroraHomeTabType.heroChip.copyWith(color: AuroraColors.olive),
      ),
    );
  }
}
