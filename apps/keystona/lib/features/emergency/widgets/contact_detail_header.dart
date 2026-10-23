import 'package:flutter/material.dart';

import '../../../core/theme/aurora_emergency_contacts.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';
import '../contacts_copy.dart';
import 'contact_avatar.dart';
import 'contact_pill.dart';

/// Hero of the contact page: avatar, name, "CATEGORY · PERSON" and the tags.
class ContactDetailHeader extends StatelessWidget {
  const ContactDetailHeader({
    super.key,
    required this.initials,
    required this.title,
    required this.subtitle,
    required this.pinned,
    required this.is24x7,
  });

  final String initials;
  final String title;

  /// Already uppercase, e.g. "PLUMBER · ROB JENKINS".
  final String subtitle;
  final bool pinned;
  final bool is24x7;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      children: [
        ContactAvatar(initials: initials, pinned: pinned, hero: true),
        SizedBox(height: a.of(AuroraSpacing.space3)),
        Semantics(
          header: true,
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: AuroraContactType.heroTitle,
          ),
        ),
        SizedBox(height: a.of(AuroraSpacing.space3)),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: a.of(AuroraSpacing.space2),
          runSpacing: a.of(AuroraSpacing.space2),
          children: [
            Text(subtitle, textAlign: TextAlign.center, style: AuroraType.meta),
            if (is24x7) const ContactPill(label: ContactsCopy.badge247),
            ContactPill(
              label: pinned
                  ? ContactsCopy.pinnedTag
                  : ContactsCopy.notPinnedTag,
              filled: pinned,
              muted: !pinned,
            ),
          ],
        ),
      ],
    );
  }
}
