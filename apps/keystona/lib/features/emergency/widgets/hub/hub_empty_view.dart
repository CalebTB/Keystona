import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_button.dart';
import '../../../home_profile/widgets/shared/item_row_group.dart';
import '../../hub_copy.dart';
import '../../presenters/hub_readiness.dart';
import '../emergency_icons.dart';
import 'hub_checklist_row.dart';
import 'hub_progress_bar.dart';

/// The Empty screen's body below the header and the Call 911 card: the
/// "be ready" pitch, progress, the five-item checklist and the CTA that names
/// the next item.
class HubEmptyView extends StatelessWidget {
  const HubEmptyView({
    super.key,
    required this.readiness,
    required this.onOpen,
  });

  final HubReadiness readiness;

  /// Opens a checklist item: Setup for a shutoff, a list for the others.
  final void Function(HubNextStep step) onOpen;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final next = readiness.next;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(HubCopy.emptyHeading, style: AuroraType.h1),
        SizedBox(height: a.of(AuroraSpacing.space3)),
        Text(
          HubCopy.emptyBody,
          style: AuroraSharedType.stateBody.copyWith(
            color: AuroraColors.inkSecondary,
          ),
        ),
        SizedBox(height: a.of(AuroraSpacing.space7)),
        HubProgressBar(ready: readiness.ready, total: HubReadiness.total),
        SizedBox(height: a.of(AuroraSpacing.space5)),
        ItemRowGroup(
          children: [
            _row(
              HubNextStep.water,
              EmergencyIcons.forType('water'),
              HubCopy.checklistWater,
              HubCopy.checklistWaterCaption,
              readiness.water,
              next,
            ),
            _row(
              HubNextStep.gas,
              EmergencyIcons.forType('gas'),
              HubCopy.checklistGas,
              HubCopy.checklistGasCaption,
              readiness.gas,
              next,
            ),
            _row(
              HubNextStep.electrical,
              EmergencyIcons.forType('electrical'),
              HubCopy.checklistElectric,
              HubCopy.checklistElectricCaption,
              readiness.electrical,
              next,
            ),
            _row(
              HubNextStep.contacts,
              EmergencyIcons.contacts,
              HubCopy.checklistContacts,
              HubCopy.checklistContactsCaption,
              readiness.contacts,
              next,
            ),
            _row(
              HubNextStep.insurance,
              EmergencyIcons.insurance,
              HubCopy.checklistInsurance,
              HubCopy.checklistInsuranceCaption,
              readiness.insurance,
              next,
            ),
          ],
        ),
        if (next != null) ...[
          SizedBox(height: a.of(AuroraSpacing.space7)),
          PrimaryButton(
            label: HubCopy.cta(next),
            expand: true,
            onPressed: () => onOpen(next),
          ),
        ],
      ],
    );
  }

  Widget _row(
    HubNextStep step,
    IconData icon,
    String title,
    String caption,
    bool done,
    HubNextStep? next,
  ) => HubChecklistRow(
    icon: icon,
    title: title,
    caption: caption,
    done: done,
    next: step == next,
    onTap: () => onOpen(step),
  );
}
