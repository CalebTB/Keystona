import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../phases_copy.dart';
import 'phase_dashed_border.dart';
import 'phase_option_grid.dart';

/// PhaseEdit's STATUS radios: 44 pt options; moves the status machine does not
/// allow are dashed and do nothing.
class PhaseStatusPicker extends StatelessWidget {
  const PhaseStatusPicker({
    super.key,
    required this.selected,
    required this.allowed,
    required this.onPick,
  });

  final String selected;

  /// Status values that may be picked (see `allowedPhaseStatuses`).
  final List<String> allowed;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return PhaseOptionGrid(
      labels: [for (final s in PhasesCopy.statuses) s.$2],
      labelStyle: AuroraType.buttonSm,
      gap: a.of(AuroraSpacing.space2),
      optionPadding: a.of(AuroraSpacing.space3),
      builder: (context, i) {
        final (value, label) = PhasesCopy.statuses[i];
        final on = selected == value;
        final off = !allowed.contains(value);
        final box = Container(
          constraints: BoxConstraints(minHeight: a.minControl(AuroraSizes.minTouch)),
          alignment: Alignment.center,
          padding: EdgeInsets.symmetric(horizontal: a.of(AuroraSpacing.space3)),
          decoration: BoxDecoration(
            color: on ? AuroraColors.ink : null,
            borderRadius: AuroraRadius.md,
            border: off
                ? null
                : Border.all(
                    color: on ? AuroraColors.ink : AuroraColors.inkInputBorder,
                    width: on ? AuroraBorders.emphasis : AuroraBorders.regular,
                  ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: AuroraType.buttonSm.copyWith(
              color: on
                  ? AuroraColors.paper
                  : off
                      ? AuroraColors.inkCheckBorder
                      : AuroraColors.inkBody,
            ),
          ),
        );
        return Semantics(
          inMutuallyExclusiveGroup: true,
          checked: on,
          enabled: !off,
          label: label,
          child: ExcludeSemantics(
            child: AuroraPressable(
              onTap: off ? null : () => onPick(value),
              child: off
                  ? PhaseDashedBorder(
                      color: AuroraColors.inkTileBorder,
                      radius: AuroraRadius.md,
                      child: box,
                    )
                  : box,
            ),
          ),
        );
      },
    );
  }
}
