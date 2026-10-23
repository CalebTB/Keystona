import 'package:flutter/material.dart';

import '../../../core/theme/aurora_emergency_contacts.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';
import '../contacts_copy.dart';

/// "EMERGENCY · WORKS OFFLINE" and the "Who to call" title.
class ContactsHeader extends StatelessWidget {
  const ContactsHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(ContactsCopy.eyebrow, style: AuroraType.label),
        SizedBox(height: a.of(AuroraSpacing.space2)),
        Semantics(
          header: true,
          child: Text(ContactsCopy.title, style: AuroraContactType.pageTitle),
        ),
      ],
    );
  }
}
