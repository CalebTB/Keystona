import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_glide_group.dart';

/// A segmented control: the selected segment is a solid ink pill with paper
/// text. C13: the pill glides to the tapped segment. Each segment is at least
/// 44 pt tall to touch.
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
    final labelOf = {for (final o in options) o.value: o.label};
    return Container(
      padding: a.all(AuroraSpacing.space1),
      decoration: BoxDecoration(
        borderRadius: AuroraRadius.md,
        border: Border.all(
          color: AuroraColors.inkInputBorder,
          width: AuroraBorders.regular,
        ),
      ),
      child: AuroraGlideGroup<T>(
        values: [for (final o in options) o.value],
        selected: selected,
        onChanged: onChanged,
        wrap: false,
        semanticLabelOf: (v) => labelOf[v] ?? '',
        itemBuilder: (context, v, isSelected) => Container(
          constraints: BoxConstraints(
            minHeight: a.minControl(AuroraSizes.buttonHeightSm),
          ),
          alignment: Alignment.center,
          padding: a.symmetric(horizontal: AuroraSpacing.space3),
          child: AuroraGlideLabel(
            selected: isSelected,
            selectedColor: AuroraColors.paper,
            unselectedColor: AuroraColors.inkBody,
            builder: (context, color) => Text(
              labelOf[v] ?? '',
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: AuroraType.chip.copyWith(color: color),
            ),
          ),
        ),
      ),
    );
  }
}
