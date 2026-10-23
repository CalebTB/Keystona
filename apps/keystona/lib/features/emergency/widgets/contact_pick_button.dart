import 'package:flutter/material.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_emergency_contacts.dart';
import '../../../core/theme/aurora_radius.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_sizes.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';
import '../../../core/widgets/aurora/aurora_pressable.dart';
import '../contacts_copy.dart';

/// Cobalt outline "Pick from my phone's contacts".
class ContactPickButton extends StatelessWidget {
  const ContactPickButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return AuroraPressable(
      onTap: onTap,
      semanticLabel: ContactsCopy.pickFromPhone,
      child: Container(
        constraints: BoxConstraints(
          minHeight: a.minControl(AuroraContactSizes.pickButton),
        ),
        padding: a.symmetric(horizontal: AuroraSpacing.space7),
        decoration: BoxDecoration(
          borderRadius: AuroraRadius.lg,
          border: Border.all(
            color: AuroraColors.cobalt,
            width: AuroraBorders.emphasis,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.contacts_outlined,
              size: a.of(AuroraContactSizes.callGlyph),
              color: AuroraColors.cobalt,
            ),
            SizedBox(width: a.of(AuroraSpacing.space3)),
            Flexible(
              child: Text(
                ContactsCopy.pickFromPhone,
                textAlign: TextAlign.center,
                style: AuroraType.button.copyWith(color: AuroraColors.cobalt),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
