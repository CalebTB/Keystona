import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_emergency_hub.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../models/emergency_contact.dart';
import '../../models/shutoff_detail.dart';
import '../../models/shutoff_local.dart';
import '../../models/shutoff_photo.dart';
import '../../models/utility_shutoff.dart';
import '../../presenters/shutoff_calls.dart';
import '../../presenters/shutoff_detail_rows.dart';
import '../../presenters/shutoff_photo_draft.dart';
import '../../presenters/shutoff_steps.dart';
import '../../shutoff_copy.dart';
import '../emergency_icons.dart';
import '../emergency_offline_note.dart';
import 'breaker_map_section.dart';
import 'gas_alert_card.dart';
import 'shutoff_call_card.dart';
import 'shutoff_details_section.dart';
import 'shutoff_how_section.dart';
import 'shutoff_locals_section.dart';
import 'shutoff_notes_section.dart';
import 'shutoff_notice_card.dart';
import 'shutoff_title_block.dart';
import 'shutoff_where_section.dart';

/// A set-up shutoff page below the top bar: Water, Gas or Electrical, which
/// share the heading, WHERE, HOW, call cards and the offline footer and differ
/// in the gas alert, the water locals and the electrical breaker map.
class ShutoffDetailBody extends StatelessWidget {
  const ShutoffDetailBody({
    super.key,
    required this.detail,
    required this.contacts,
    required this.onCall911,
    required this.onCall,
    required this.onAddLocal,
    required this.onOpenLocal,
  });

  final ShutoffDetail detail;
  final List<EmergencyContact> contacts;
  final VoidCallback onCall911;
  final void Function(String phone) onCall;
  final VoidCallback onAddLocal;
  final void Function(ShutoffLocal local) onOpenLocal;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final shutoff = detail.shutoff;
    final type = shutoff.utilityType;
    final electrical = type == 'electrical';
    ShutoffPhotoDraft photo(String photoType) => ShutoffPhotoDraft.of(
          photoType,
          detail.mainPhotos,
          detail.photoUrls,
        );
    final notes = shutoff.specialInstructions?.trim();
    final calls = ShutoffCalls.build(shutoff, contacts);
    final sections = <Widget>[
      ShutoffTitleBlock(utilityType: type, ready: shutoff.isComplete),
      if (type == 'gas') GasAlertCard(onCall911: onCall911),
      ShutoffWhereSection(
        location: shutoff.locationDescription,
        photo: photo(ShutoffPhotoTypes.wide),
      ),
      ShutoffHowSection(
        label: electrical ? ShutoffCopy.howElectric : ShutoffCopy.how,
        steps: ShutoffSteps.forShutoff(shutoff),
        closeup: electrical ? null : photo(ShutoffPhotoTypes.closeup),
        warning: electrical ? const _WaterWarning() : null,
      ),
      if (type == 'gas') const _KeepOffNotice(),
      if (electrical)
        BreakerMapSection(
          breakers: shutoff.breakers,
          mainAmps: shutoff.mainBreakerAmperage,
        )
      else
        ShutoffDetailsSection(rows: ShutoffDetailRows.build(shutoff)),
      if (notes != null && notes.isNotEmpty) ShutoffNotesSection(text: notes),
      if (type == 'water')
        ShutoffLocalsSection(
          locals: detail.locals,
          onOpen: onOpenLocal,
          onAdd: onAddLocal,
        ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final section in sections) ...[
          section,
          SizedBox(height: a.of(AuroraSpacing.space8)),
        ],
        for (final call in calls) ...[
          ShutoffCallCard(
            title: call.title,
            meta: call.meta,
            onTap: () => onCall(call.phone),
          ),
          SizedBox(height: a.of(AuroraSpacing.space5)),
        ],
        SizedBox(height: a.of(AuroraSpacing.space3)),
        const EmergencyOfflineNote(),
      ],
    );
  }
}

/// "Standing water near the panel?" in a coral outline.
class _WaterWarning extends StatelessWidget {
  const _WaterWarning();

  @override
  Widget build(BuildContext context) {
    final style = AuroraEmergencyType.noticeBody.copyWith(
      color: AuroraEmergencyColors.warningBody,
    );
    return ShutoffNoticeCard(
      icon: EmergencyIcons.warning,
      iconColor: AuroraColors.coralDeep,
      borderColor: AuroraColors.coral,
      child: Text.rich(
        TextSpan(
          style: style,
          children: [
            TextSpan(
              text: ShutoffCopy.waterWarningTitle,
              style: style.copyWith(
                fontWeight: FontWeight.w700,
                color: AuroraColors.coralDeep,
              ),
            ),
            const TextSpan(text: ShutoffCopy.waterWarningBody),
          ],
        ),
      ),
    );
  }
}

/// "Don't turn it back on yourself" in an amber outline.
class _KeepOffNotice extends StatelessWidget {
  const _KeepOffNotice();

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return ShutoffNoticeCard(
      icon: EmergencyIcons.warning,
      iconColor: AuroraColors.amberDeep,
      borderColor: AuroraColors.amber,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            ShutoffCopy.gasKeepOffTitle,
            style: AuroraEmergencyType.noticeTitle,
          ),
          SizedBox(height: a.of(AuroraSpacing.space1)),
          Text(
            ShutoffCopy.gasKeepOffBody,
            style: AuroraEmergencyType.noticeBody,
          ),
        ],
      ),
    );
  }
}
