import 'package:flutter/material.dart';

import '../../../core/theme/aurora_emergency_contacts.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../models/emergency_contact.dart';
import '../contacts_copy.dart';
import '../presenters/contact_presenter.dart';
import 'contact_card.dart';
import 'contact_gutter.dart';
import 'contact_group_card.dart';
import 'contact_section_label.dart';

/// The "PINNED" and "EVERYONE ELSE" cards of the contacts list.
class ContactsSections extends StatelessWidget {
  const ContactsSections({
    super.key,
    required this.pinned,
    required this.rest,
    required this.onOpen,
    required this.onCall,
  });

  final List<EmergencyContact> pinned;
  final List<EmergencyContact> rest;
  final ValueChanged<EmergencyContact> onOpen;
  final ValueChanged<EmergencyContact> onCall;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return ContactGutter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (pinned.isNotEmpty)
            _Section(
              header: ContactsCopy.pinnedHeader,
              contacts: pinned,
              onOpen: onOpen,
              onCall: onCall,
            ),
          if (pinned.isNotEmpty && rest.isNotEmpty)
            SizedBox(height: a.of(AuroraContactSizes.sectionGap)),
          if (rest.isNotEmpty)
            _Section(
              header: ContactsCopy.restHeader,
              contacts: rest,
              onOpen: onOpen,
              onCall: onCall,
            ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.header,
    required this.contacts,
    required this.onOpen,
    required this.onCall,
  });

  final String header;
  final List<EmergencyContact> contacts;
  final ValueChanged<EmergencyContact> onOpen;
  final ValueChanged<EmergencyContact> onCall;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ContactSectionLabel(header),
        SizedBox(height: a.of(AuroraSpacing.space3)),
        ContactGroupCard(
          children: [
            for (final c in contacts)
              ContactCard(
                key: ValueKey(c.id),
                title: ContactPresenter.title(c),
                initials: ContactPresenter.initials(ContactPresenter.title(c)),
                meta: ContactPresenter.meta(c),
                pinned: c.isFavorite,
                is24x7: c.is24x7,
                onTap: () => onOpen(c),
                onCall: () => onCall(c),
              ),
          ],
        ),
      ],
    );
  }
}
