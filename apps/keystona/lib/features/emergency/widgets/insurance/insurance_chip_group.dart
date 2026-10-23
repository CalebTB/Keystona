import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_emergency_insurance.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_chip.dart';

/// A caption above a wrapping row of single-choice chips (ink fill when
/// selected). Wraps to more lines instead of overflowing.
class InsuranceChipGroup<T> extends StatelessWidget {
  const InsuranceChipGroup({
    super.key,
    required this.label,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final List<({T value, String label})> options;
  final T? selected;
  final void Function(T value) onSelected;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AuroraType.label),
        SizedBox(height: a.of(AuroraSpacing.space3)),
        Wrap(
          spacing: a.of(AuroraInsurance.chipGap),
          runSpacing: a.of(AuroraInsurance.chipGap),
          children: [
            for (final o in options)
              FilterPill(
                label: o.label,
                selected: o.value == selected,
                onTap: () => onSelected(o.value),
              ),
          ],
        ),
      ],
    );
  }
}
