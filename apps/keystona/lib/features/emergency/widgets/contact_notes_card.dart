import 'package:flutter/material.dart';

import '../../../core/theme/aurora_emergency_contacts.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import 'contact_group_card.dart';

/// The free-text notes in a bordered card.
class ContactNotesCard extends StatelessWidget {
  const ContactNotesCard({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return ContactGroupCard(
      children: [
        Padding(
          padding: context.aurora.all(AuroraSpacing.space6),
          child: Text(text, style: AuroraContactType.notes),
        ),
      ],
    );
  }
}
