import 'package:flutter/material.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_projects_people_docs.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_sizes.dart';
import '../../../core/widgets/aurora/aurora_pressable.dart';
import '../../../core/widgets/aurora/aurora_select_field.dart';
import '../presenters/projdoc_format.dart';

/// A date field that opens the platform date picker. With [onClear] a clear
/// action replaces the calendar glyph while a date is set.
class ProjdocDateField extends StatelessWidget {
  const ProjdocDateField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.placeholder = 'Select',
    this.helperText,
    this.onClear,
    this.clearLabel = 'Clear',
  });

  final String label;
  final DateTime? value;
  final ValueChanged<DateTime> onChanged;
  final String placeholder;
  final String? helperText;
  final VoidCallback? onClear;
  final String clearLabel;

  Future<void> _pick(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: value ?? now,
      firstDate: DateTime(now.year - AuroraPeopleSizes.dateYearsBack),
      lastDate: DateTime(now.year + AuroraPeopleSizes.dateYearsAhead),
    );
    if (picked != null) onChanged(picked);
  }

  Widget _suffix(BuildContext context) {
    final size = context.aurora.of(AuroraIconSizes.sm);
    if (onClear != null && value != null) {
      return AuroraPressable(
        onTap: onClear,
        semanticLabel: clearLabel,
        enforceTouchTarget: true,
        child: Icon(Icons.close, size: size, color: AuroraColors.inkHelper),
      );
    }
    return Icon(
      Icons.calendar_today_outlined,
      size: size,
      color: AuroraColors.inkHelper,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuroraSelectField(
      label: label,
      value: value == null ? null : ProjdocFormat.fieldDate(value!),
      placeholder: placeholder,
      helperText: helperText,
      suffix: _suffix(context),
      onTap: () => _pick(context),
    );
  }
}
