import 'package:flutter/material.dart';

import '../../../core/theme/aurora_emergency_contacts.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';
import 'contact_group_card.dart';

/// Label / value rows: MAIN, AFTER HOURS, EMAIL, HOURS. The label keeps its
/// natural width and the value takes the rest, right-aligned.
class ContactNumbersCard extends StatelessWidget {
  const ContactNumbersCard({super.key, required this.rows});

  final List<({String label, String value})> rows;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return ContactGroupCard(
      children: [
        for (final row in rows)
          Padding(
            padding: a.symmetric(
              horizontal: AuroraSpacing.space6,
              vertical: AuroraSpacing.space5,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(row.label, style: AuroraType.label),
                SizedBox(width: a.of(AuroraSpacing.space5)),
                Expanded(
                  child: Text(
                    row.value,
                    textAlign: TextAlign.end,
                    style: AuroraContactType.value,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
