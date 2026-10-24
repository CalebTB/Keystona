import 'package:flutter/material.dart';

import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';
import '../../../core/widgets/aurora/aurora_chip.dart';

/// A labeled single-choice chip row ("WHAT KIND", "WHO'S DOING IT"). Chips
/// wrap onto the next line when they do not fit.
class ProjectChoiceChips<T> extends StatelessWidget {
  const ProjectChoiceChips({
    super.key,
    required this.label,
    required this.options,
    required this.selected,
    required this.onChanged,
  });

  final String label;
  final List<({T value, String label})> options;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(header: true, child: Text(label, style: AuroraType.label)),
        SizedBox(height: a.of(AuroraSpacing.space3)),
        Wrap(
          spacing: a.of(AuroraSpacing.space2),
          runSpacing: a.of(AuroraSpacing.space2),
          children: [
            for (final o in options)
              FilterPill(
                label: o.label,
                selected: o.value == selected,
                onTap: () => onChanged(o.value),
              ),
          ],
        ),
      ],
    );
  }
}
