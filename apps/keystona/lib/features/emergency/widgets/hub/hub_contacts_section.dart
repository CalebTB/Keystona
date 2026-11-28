import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_emergency_hub.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../../home_profile/widgets/shared/dashed_action_button.dart';
import '../../../home_profile/widgets/shared/item_row_group.dart';
import '../../../home_profile/widgets/shared/mono_section_label.dart';
import '../../hub_copy.dart';
import '../../models/emergency_contact.dart';
import '../../presenters/hub_rows.dart';
import '../emergency_icons.dart';
import 'hub_call_row.dart';

/// "WHO TO CALL · 2 PINNED", the "All 6" link and the pinned contacts. With
/// none pinned a dashed row sends the user to the contacts list.
class HubContactsSection extends StatelessWidget {
  const HubContactsSection({
    super.key,
    required this.pinned,
    required this.total,
    required this.onSeeAll,
    required this.onOpen,
    required this.onCall,
  });

  final List<EmergencyContact> pinned;
  final int total;
  final VoidCallback onSeeAll;
  final void Function(EmergencyContact contact) onOpen;
  final void Function(EmergencyContact contact) onCall;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: MonoSectionLabel(HubCopy.whoToCallLabel(pinned.length)),
            ),
            AuroraPressable(
              onTap: onSeeAll,
              semanticLabel: HubCopy.allContacts(total),
              enforceTouchTarget: true,
              child: Text(
                HubCopy.allContacts(total),
                style: AuroraEmergencyType.link,
              ),
            ),
          ],
        ),
        SizedBox(height: a.of(AuroraSpacing.space3)),
        if (pinned.isEmpty)
          DashedActionButton(
            icon: EmergencyIcons.add,
            label: HubCopy.pinnedContactsEmpty,
            onTap: onSeeAll,
          )
        else
          ItemRowGroup(
            children: [
              for (final contact in pinned)
                HubCallRow(
                  leading: _Avatar(
                    HubRows.initials(HubRows.contactTitle(contact)),
                  ),
                  title: HubRows.contactTitle(contact),
                  tag: contact.is24x7 ? HubCopy.always : null,
                  meta: HubRows.contactMeta(contact),
                  onOpen: () => onOpen(contact),
                  callLabel: HubCopy.callLabel(HubRows.contactTitle(contact)),
                  onCall: () => onCall(contact),
                ),
            ],
          ),
      ],
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar(this.initials);

  final String initials;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return ExcludeSemantics(
      child: Container(
        width: a.of(AuroraEmergencySizes.tile),
        height: a.of(AuroraEmergencySizes.tile),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: AuroraColors.inkTileBorder,
            width: AuroraBorders.regular,
          ),
        ),
        child: Center(
          child: Text(initials, style: AuroraEmergencyType.initials),
        ),
      ),
    );
  }
}
