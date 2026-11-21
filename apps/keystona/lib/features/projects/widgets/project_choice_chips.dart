import 'package:flutter/material.dart';

import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';
import '../../../core/widgets/aurora/aurora_chip.dart';
import '../../../core/widgets/aurora/aurora_glide_group.dart';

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
    final labelOf = {for (final o in options) o.value: o.label};
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(header: true, child: Text(label, style: AuroraType.label)),
        SizedBox(height: a.of(AuroraSpacing.space3)),
        AuroraGlideGroup<T>(
          values: [for (final o in options) o.value],
          selected: selected,
          onChanged: onChanged,
          spacing: a.of(AuroraSpacing.space2),
          runSpacing: a.of(AuroraSpacing.space2),
          semanticLabelOf: (v) => labelOf[v] ?? '',
          itemBuilder: (context, v, isSelected) =>
              FilterPillFace(label: labelOf[v] ?? '', selected: isSelected),
        ),
      ],
    );
  }
}
