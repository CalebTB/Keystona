import 'package:flutter/material.dart';

import '../../../core/theme/aurora_emergency_contacts.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';

/// The 10 pt tracked label above a card ("NUMBERS"), with an optional note at
/// the right.
class ContactSectionLabel extends StatelessWidget {
  const ContactSectionLabel(this.text, {super.key, this.trailing});

  final String text;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: a.of(AuroraContactSizes.labelMin)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              text.toUpperCase(),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AuroraType.label,
            ),
          ),
          if (trailing != null) ...[
            SizedBox(width: a.of(AuroraSpacing.space3)),
            Flexible(
              child: Text(
                trailing!.toUpperCase(),
                maxLines: 2,
                textAlign: TextAlign.end,
                overflow: TextOverflow.ellipsis,
                style: AuroraType.meta,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
