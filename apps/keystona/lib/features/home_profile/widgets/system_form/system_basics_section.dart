import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_home_b.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/widgets/aurora/aurora_select_field.dart';
import '../../../../core/widgets/aurora/aurora_shake.dart';
import '../../../../core/widgets/aurora/aurora_text_field.dart';
import '../../forms/system_form_controller.dart';
import '../../models/system.dart';
import '../../systems_copy.dart';
import 'option_picker.dart';

/// CATEGORY and NAME, the two required fields.
class SystemBasicsSection extends StatelessWidget {
  const SystemBasicsSection({
    super.key,
    required this.form,
    this.nameKey,
    this.nameShake,
  });

  final SystemFormController form;

  /// A6: found by the screen to scroll the empty name into view.
  final GlobalKey? nameKey;

  /// A6: shakes the name when Save is tapped without one.
  final AuroraShakeController? nameShake;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AuroraSelectField(
          label: SystemsCopy.category,
          required: true,
          value: form.category.label,
          onTap: () async {
            final picked = await pickOption<SystemCategory>(
              context,
              title: SystemsCopy.categorySheet,
              options: SystemCategory.values,
              labelOf: (c) => c.label,
            );
            if (picked != null) form.setCategory(picked);
          },
        ),
        SizedBox(height: a.of(AuroraSpacing.space6)),
        _shaking(
          nameShake,
          KeyedSubtree(
            key: nameKey,
            child: AuroraTextField(
              label: SystemsCopy.nameLabel,
              controller: form.name,
              required: true,
              hintText: SystemsCopy.nameHint,
              helperText: SystemsCopy.nameHelper,
              maxLength: AuroraHomeBSizes.nameMaxLength,
              validator: (v) =>
                  (v ?? '').trim().isEmpty ? SystemsCopy.nameRequired : null,
            ),
          ),
        ),
      ],
    );
  }
}

Widget _shaking(AuroraShakeController? c, Widget child) =>
    c == null ? child : AuroraShake(controller: c, child: child);
