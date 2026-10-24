import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_projects_phases.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../phases_copy.dart';
import 'phase_option_grid.dart';

/// Planned | Active | Done | Skip control of an expanded phase row (ink pill
/// on the selected option). Every move is allowed here; PhaseEdit has the
/// stricter machine.
class PhaseStatusSegments extends StatelessWidget {
  const PhaseStatusSegments({
    super.key,
    required this.status,
    required this.onPick,
  });

  final String status;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Semantics(
      container: true,
      label: PhasesCopy.statusLabel,
      child: Container(
        padding: EdgeInsets.all(a.of(AuroraPhaseSizes.segmentPad)),
        decoration: BoxDecoration(
          borderRadius: AuroraRadius.md,
          border: Border.all(
            color: AuroraColors.inkBorder,
            width: AuroraBorders.regular,
          ),
        ),
        child: PhaseOptionGrid(
          labels: [for (final s in PhasesCopy.statuses) s.$2],
          labelStyle: AuroraType.buttonSm,
          gap: a.of(AuroraPhaseSizes.segmentGap),
          optionPadding: a.of(AuroraSpacing.space2),
          builder: (context, i) {
            final (value, label) = PhasesCopy.statuses[i];
            final selected = status == value;
            return AuroraPressable(
              onTap: () => onPick(value),
              selected: selected,
              semanticLabel: label,
              enforceTouchTarget: true,
              child: Container(
                constraints: BoxConstraints(
                  minHeight: a.minControl(AuroraPhaseSizes.segmentHeight),
                ),
                alignment: Alignment.center,
                padding: EdgeInsets.symmetric(horizontal: a.of(AuroraSpacing.space2)),
                decoration: BoxDecoration(
                  color: selected ? AuroraColors.ink : null,
                  borderRadius: AuroraPhaseRadius.segment,
                ),
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: AuroraType.buttonSm.copyWith(
                    color: selected ? AuroraColors.paper : AuroraColors.inkBody,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
