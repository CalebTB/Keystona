import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../home_profile/widgets/shared/dashed_action_button.dart';
import '../../../home_profile/widgets/shared/item_row_group.dart';
import '../../../home_profile/widgets/shared/mono_section_label.dart';
import '../../hub_copy.dart';
import '../../models/insurance_policy.dart';
import '../../presenters/hub_rows.dart';
import '../emergency_icons.dart';
import 'hub_call_row.dart';
import 'hub_icon_tile.dart';

/// "INSURANCE" and the policies, each with a claims-line call button when the
/// policy has one. With no policy a dashed row sends the user to Insurance.
class HubInsuranceSection extends StatelessWidget {
  const HubInsuranceSection({
    super.key,
    required this.policies,
    required this.onOpen,
    required this.onCall,
  });

  final List<InsurancePolicy> policies;
  final VoidCallback onOpen;
  final void Function(String phone) onCall;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const MonoSectionLabel(HubCopy.insuranceLabel),
        SizedBox(height: a.of(AuroraSpacing.space3)),
        if (policies.isEmpty)
          DashedActionButton(
            icon: EmergencyIcons.add,
            label: HubCopy.insuranceEmpty,
            onTap: onOpen,
          )
        else
          ItemRowGroup(
            children: [
              for (final policy in policies)
                HubCallRow(
                  leading: const HubIconTile(icon: EmergencyIcons.insurance),
                  title: HubRows.insuranceTitle(policy),
                  meta: HubRows.insuranceMeta(policy),
                  onOpen: onOpen,
                  callLabel: _claims(policy) == null
                      ? null
                      : HubCopy.callClaims,
                  onCall: _claims(policy) == null
                      ? null
                      : () => onCall(_claims(policy)!),
                ),
            ],
          ),
      ],
    );
  }

  static String? _claims(InsurancePolicy p) {
    final phone = p.claimsPhone?.trim();
    return phone == null || phone.isEmpty ? null : phone;
  }
}
