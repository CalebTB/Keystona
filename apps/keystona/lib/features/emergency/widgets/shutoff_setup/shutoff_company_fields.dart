import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/widgets/aurora/aurora_text_field.dart';
import '../../shutoff_copy.dart';

/// The utility company behind the call card: gas company or power company,
/// both optional.
class ShutoffCompanyFields extends StatelessWidget {
  const ShutoffCompanyFields({
    super.key,
    required this.utilityType,
    required this.name,
    required this.phone,
    required this.onChanged,
  });

  final String utilityType;
  final TextEditingController name;
  final TextEditingController phone;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final gas = utilityType == 'gas';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AuroraTextField(
          label: gas ? ShutoffCopy.gasCompany : ShutoffCopy.powerCompany,
          controller: name,
          hintText: gas
              ? ShutoffCopy.gasCompanyPlaceholder
              : ShutoffCopy.powerCompanyPlaceholder,
          onChanged: (_) => onChanged(),
        ),
        SizedBox(height: a.of(AuroraSpacing.space8)),
        AuroraTextField(
          label:
              gas ? ShutoffCopy.gasCompanyPhone : ShutoffCopy.powerCompanyPhone,
          controller: phone,
          keyboardType: TextInputType.phone,
          hintText: ShutoffCopy.phonePlaceholder,
          onChanged: (_) => onChanged(),
        ),
      ],
    );
  }
}
