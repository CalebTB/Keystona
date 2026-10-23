import 'package:flutter/material.dart';

import '../../../core/theme/aurora_emergency_contacts.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';
import '../../../core/widgets/aurora/aurora_pressable.dart';
import '../contacts_copy.dart';
import 'contact_avatar.dart';
import 'contact_call_button.dart';
import 'contact_pill.dart';

/// One row of the contacts list: avatar, name (+ 24/7), meta line, call.
/// Tapping the row opens the contact; the round button dials.
class ContactCard extends StatelessWidget {
  const ContactCard({
    super.key,
    required this.title,
    required this.initials,
    required this.meta,
    required this.pinned,
    required this.is24x7,
    required this.onTap,
    required this.onCall,
  });

  final String title;
  final String initials;
  final String meta;
  final bool pinned;
  final bool is24x7;
  final VoidCallback onTap;
  final VoidCallback onCall;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: a.minControl(AuroraContactSizes.rowMin),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          a.of(AuroraSpacing.space6),
          a.of(AuroraSpacing.space4),
          a.of(AuroraSpacing.space3),
          a.of(AuroraSpacing.space4),
        ),
        child: Row(
          children: [
            Expanded(
              child: AuroraPressable(
                onTap: onTap,
                semanticLabel: title,
                child: Row(
                  children: [
                    ContactAvatar(initials: initials, pinned: pinned),
                    SizedBox(width: a.of(AuroraSpacing.space5)),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AuroraContactType.rowName,
                                ),
                              ),
                              if (is24x7) ...[
                                SizedBox(width: a.of(AuroraSpacing.space2)),
                                const ContactPill(
                                  label: ContactsCopy.badge247,
                                ),
                              ],
                            ],
                          ),
                          SizedBox(height: a.of(AuroraSpacing.space1)),
                          Text(
                            meta,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AuroraType.meta,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(width: a.of(AuroraSpacing.space5)),
            ContactCallButton(
              label: ContactsCopy.callLabel(title),
              onTap: onCall,
            ),
          ],
        ),
      ),
    );
  }
}
