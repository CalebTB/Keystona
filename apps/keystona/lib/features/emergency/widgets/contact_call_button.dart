import 'package:flutter/material.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_emergency_contacts.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_sizes.dart';
import '../../../core/widgets/aurora/aurora_pressable.dart';

/// Round cobalt-outline phone button on a contact row.
class ContactCallButton extends StatelessWidget {
  const ContactCallButton({
    super.key,
    required this.label,
    required this.onTap,
  });

  /// Spoken label, e.g. "Call J&R Plumbing".
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final side = a.minControl(AuroraSizes.minTouch);
    return AuroraPressable(
      onTap: onTap,
      semanticLabel: label,
      child: Container(
        width: side,
        height: side,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: AuroraColors.cobalt,
            width: AuroraBorders.emphasis,
          ),
        ),
        child: Icon(
          Icons.phone_outlined,
          size: a.of(AuroraContactSizes.callGlyph),
          color: AuroraColors.cobalt,
        ),
      ),
    );
  }
}
