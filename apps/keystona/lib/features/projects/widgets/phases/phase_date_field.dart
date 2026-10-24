import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_field_chrome.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../phases_copy.dart';

/// A tappable date field (label above, calendar icon right). [error] turns the
/// border coral (the end date is before the start).
class PhaseDateField extends StatelessWidget {
  const PhaseDateField({
    super.key,
    required this.label,
    required this.value,
    required this.onTap,
    this.error = false,
  });

  final String label;

  /// Formatted date; null shows the placeholder.
  final String? value;
  final VoidCallback onTap;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final has = value != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        AuroraFieldLabel(label: label, isRequired: false),
        SizedBox(height: a.of(AuroraSpacing.space2)),
        AuroraPressable(
          onTap: onTap,
          semanticLabel: has ? '$label, $value' : label,
          child: AuroraFieldBox(
            error: error,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    has ? value! : PhasesCopy.pickDate,
                    style: AuroraType.input.copyWith(
                      color: has ? AuroraColors.ink : AuroraColors.inkPlaceholder,
                    ),
                  ),
                ),
                SizedBox(width: a.of(AuroraSpacing.space3)),
                Icon(
                  Icons.calendar_today_outlined,
                  size: a.of(AuroraIconSizes.md),
                  color: AuroraColors.inkHelper,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
