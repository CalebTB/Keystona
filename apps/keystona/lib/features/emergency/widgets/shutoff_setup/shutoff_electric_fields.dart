import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/widgets/aurora/aurora_text_field.dart';
import '../../models/breaker_entry.dart';
import '../../shutoff_copy.dart';
import 'breaker_editor.dart';

/// The electrical panel's own fields: the main breaker's size and place, and
/// the breaker map.
class ShutoffElectricFields extends StatelessWidget {
  const ShutoffElectricFields({
    super.key,
    this.ampsValidator,
    required this.amps,
    required this.mainWhere,
    required this.breakers,
    required this.onChanged,
    required this.onBreakers,
  });

  final TextEditingController amps;
  final TextEditingController mainWhere;
  final List<BreakerEntry> breakers;
  final VoidCallback onChanged;
  final ValueChanged<List<BreakerEntry>> onBreakers;

  /// Help for the field when it is invalid; null while it is fine.
  final String? Function(String?)? ampsValidator;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final gap = SizedBox(height: a.of(AuroraSpacing.space8));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AuroraTextField(
          label: ShutoffCopy.mainAmps,
          controller: amps,
          validator: ampsValidator,
          keyboardType: TextInputType.number,
          hintText: ShutoffCopy.mainAmpsPlaceholder,
          onChanged: (_) => onChanged(),
        ),
        gap,
        AuroraTextField(
          label: ShutoffCopy.mainWhere,
          controller: mainWhere,
          hintText: ShutoffCopy.mainWherePlaceholder,
          onChanged: (_) => onChanged(),
        ),
        gap,
        BreakerEditor(initial: breakers, onChanged: onBreakers),
      ],
    );
  }
}
