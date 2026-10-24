import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../phases_rules.dart';
import 'phase_segments_bar.dart';
import 'phase_tone_colors.dart';

/// The plan at a glance: "Phase 3 of 5 · Tile & fixtures", its date range, the
/// segment bar and "$13,000 of $14,500 given to phases" with its chip.
class PhasesSummaryCard extends StatelessWidget {
  const PhasesSummaryCard({
    super.key,
    required this.title,
    required this.range,
    required this.segments,
    required this.planText,
    required this.chip,
  });

  final String title;
  final String range;
  final List<PhaseSegment> segments;
  final String planText;

  /// Null hides the chip (no budget to split).
  final PhasePlanChip? chip;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Semantics(
      container: true,
      label: '$title. $planText',
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: a.of(AuroraSpacing.space7),
          vertical: a.of(AuroraSpacing.space6),
        ),
        decoration: BoxDecoration(
          borderRadius: AuroraRadius.xl,
          border: Border.all(color: AuroraColors.inkBorder, width: AuroraBorders.regular),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    title,
                    style: AuroraType.rowTitle,
                  ),
                ),
                if (range.isNotEmpty) ...[
                  SizedBox(width: a.of(AuroraSpacing.space3)),
                  Flexible(
                    child: Text(range, textAlign: TextAlign.end, style: AuroraType.meta),
                  ),
                ],
              ],
            ),
            if (segments.isNotEmpty) ...[
              SizedBox(height: a.of(AuroraSpacing.space4)),
              PhaseSegmentsBar(segments: segments),
            ],
            SizedBox(height: a.of(AuroraSpacing.space4)),
            const Divider(
              height: AuroraBorders.hairline,
              thickness: AuroraBorders.hairline,
              color: AuroraColors.inkBorder,
            ),
            SizedBox(height: a.of(AuroraSpacing.space4)),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    planText,
                    style: AuroraType.body.copyWith(color: AuroraColors.inkBody),
                  ),
                ),
                if (chip != null) ...[
                  SizedBox(width: a.of(AuroraSpacing.space3)),
                  Flexible(child: _PlanChip(chip: chip!)),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PlanChip extends StatelessWidget {
  const _PlanChip({required this.chip});

  final PhasePlanChip chip;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final color = chip.tone == PhaseTone.quiet
        ? AuroraColors.inkSecondary
        : chip.tone.text;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: a.of(AuroraSpacing.space3),
        vertical: a.of(AuroraSpacing.space1),
      ),
      decoration: BoxDecoration(
        borderRadius: AuroraRadius.full,
        border: Border.all(
          color: chip.tone == PhaseTone.quiet ? AuroraColors.inkInputBorder : chip.tone.bar,
          width: AuroraBorders.regular,
        ),
      ),
      child: Text(
        chip.text,
        textAlign: TextAlign.center,
        style: AuroraType.labelSm.copyWith(color: color),
      ),
    );
  }
}
