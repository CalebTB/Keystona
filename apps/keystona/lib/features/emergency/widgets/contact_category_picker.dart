import 'package:flutter/material.dart';

import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';
import '../../../core/widgets/aurora/aurora_chip.dart';
import '../contacts_copy.dart';
import '../presenters/contact_form_values.dart';

/// "WHAT THEY DO": one chip per trade, wrapping onto more lines when needed.
class ContactCategoryPicker extends StatelessWidget {
  const ContactCategoryPicker({
    super.key,
    required this.category,
    required this.onChanged,
  });

  final String category;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(ContactsCopy.whatTheyDo, style: AuroraType.label),
        SizedBox(height: a.of(AuroraSpacing.space3)),
        Wrap(
          spacing: a.of(AuroraSpacing.space2),
          runSpacing: a.of(AuroraSpacing.space2),
          children: [
            for (final chip in ContactCategoryChips.all)
              FilterPill(
                label: chip.label,
                selected: ContactCategoryChips.isSelected(chip.value, category),
                onTap: () => onChanged(chip.value),
              ),
          ],
        ),
      ],
    );
  }
}
