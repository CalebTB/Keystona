import 'package:flutter/material.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_emergency_contacts.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/widgets/aurora/aurora_pressable.dart';
import '../contacts_copy.dart';

/// "No one matches. Add someone" under a search or filter with no results.
class ContactsNoMatch extends StatelessWidget {
  const ContactsNoMatch({super.key, required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Padding(
      padding: a.symmetric(
        horizontal: AuroraSpacing.space7,
        vertical: AuroraSpacing.space9,
      ),
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(ContactsCopy.noMatch, style: AuroraContactType.noMatch),
          AuroraPressable(
            onTap: onAdd,
            semanticLabel: ContactsCopy.noMatchAction,
            enforceTouchTarget: true,
            child: Text(
              ContactsCopy.noMatchAction,
              style: AuroraContactType.noMatch.copyWith(
                color: AuroraColors.cobalt,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
