import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';

/// A segmented control: the selected segment is solid ink with paper text.
/// Each segment is at least 44 pt tall to touch.
class BudgetSegmented<T> extends StatelessWidget {
  const BudgetSegmented({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
  });

  /// Value and label of each segment, in order.
  final List<({T value, String label})> options;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Container(
      padding: a.all(AuroraSpacing.space1),
      decoration: BoxDecoration(
        borderRadius: AuroraRadius.md,
        border: Border.all(
          color: AuroraColors.inkInputBorder,
          width: AuroraBorders.regular,
        ),
      ),
      child: Row(
        children: [
          for (final o in options)
            Expanded(
              child: AuroraPressable(
                onTap: () => onChanged(o.value),
                selected: o.value == selected,
                semanticLabel: o.label,
                child: Container(
                  constraints: BoxConstraints(
                    minHeight: a.minControl(AuroraSizes.buttonHeightSm),
                  ),
                  alignment: Alignment.center,
                  padding: a.symmetric(horizontal: AuroraSpacing.space3),
                  decoration: BoxDecoration(
                    color: o.value == selected
                        ? AuroraColors.ink
                        : AuroraColors.paper,
                    borderRadius: AuroraRadius.sm,
                  ),
                  child: Text(
                    o.label,
                    maxLines: 2,
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    style: AuroraType.chip.copyWith(
                      color: o.value == selected
                          ? AuroraColors.paper
                          : AuroraColors.inkBody,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
