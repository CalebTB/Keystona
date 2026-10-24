import 'package:flutter/material.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_radius.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_sizes.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';
import '../../../core/widgets/aurora/aurora_pressable.dart';
import '../../../core/widgets/aurora/aurora_text_field.dart';
import '../../emergency/models/emergency_contact.dart';
import '../../emergency/presenters/contact_presenter.dart';
import '../contractors_copy.dart';
import 'contractor_avatar.dart';
import 'projdoc_group_card.dart';
import 'projdoc_sheet.dart';
import 'projdoc_sheet_frame.dart';

/// What the add-a-contractor sheet resolved to.
class ContractorPick {
  const ContractorPick.existing(this.contactId) : createNew = false;
  const ContractorPick.createNew()
      : contactId = null,
        createNew = true;

  final String? contactId;

  /// The user chose "New contact": the caller opens the add-contact sheet.
  final bool createNew;
}

/// Picks a contact from the shared pool (Emergency contacts) for this
/// project, or asks for a new one.
abstract final class ContractorPickerSheet {
  static Future<ContractorPick?> show(
    BuildContext context, {
    required List<EmergencyContact> contacts,
    required Set<String> linkedContactIds,
  }) {
    return ProjdocSheet.show<ContractorPick>(
      context,
      builder: (sheetContext) => _PickerBody(
        contacts: [
          for (final c in contacts)
            if (!linkedContactIds.contains(c.id)) c,
        ],
        onPick: (pick) => Navigator.of(sheetContext).pop(pick),
        onCancel: () => Navigator.of(sheetContext).pop(),
      ),
    );
  }
}

class _PickerBody extends StatefulWidget {
  const _PickerBody({
    required this.contacts,
    required this.onPick,
    required this.onCancel,
  });

  final List<EmergencyContact> contacts;
  final ValueChanged<ContractorPick> onPick;
  final VoidCallback onCancel;

  @override
  State<_PickerBody> createState() => _PickerBodyState();
}

class _PickerBodyState extends State<_PickerBody> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<EmergencyContact> get _matches {
    final q = _search.text.trim().toLowerCase();
    if (q.isEmpty) return widget.contacts;
    return [
      for (final c in widget.contacts)
        if (ContactPresenter.searchText(c).toLowerCase().contains(q)) c,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final matches = _matches;
    return ProjdocSheetFrame(
      title: ContractorsCopy.pickTitle,
      cancelLabel: ContractorsCopy.pickCancel,
      onCancel: widget.onCancel,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _NewContactRow(
            onTap: () => widget.onPick(const ContractorPick.createNew()),
          ),
          SizedBox(height: a.of(AuroraSpacing.space7)),
          AuroraTextField(
            label: ContractorsCopy.pickSearch,
            controller: _search,
            onChanged: (_) => setState(() {}),
          ),
          SizedBox(height: a.of(AuroraSpacing.space7)),
          if (matches.isEmpty)
            Text(ContractorsCopy.pickNone, style: AuroraType.body)
          else
            ProjdocGroupCard(
              children: [
                for (final c in matches)
                  _ContactRow(
                    contact: c,
                    onTap: () => widget.onPick(ContractorPick.existing(c.id)),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _NewContactRow extends StatelessWidget {
  const _NewContactRow({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return AuroraPressable(
      onTap: onTap,
      semanticLabel: ContractorsCopy.pickNew,
      child: Container(
        padding: a.all(AuroraSpacing.space7),
        decoration: BoxDecoration(
          borderRadius: AuroraRadius.xl,
          border: Border.all(
            color: AuroraColors.cobaltBorder,
            width: AuroraBorders.emphasis,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              ContractorsCopy.pickNew,
              style: AuroraType.button.copyWith(color: AuroraColors.cobalt),
            ),
            SizedBox(height: a.of(AuroraSpacing.space1)),
            Text(ContractorsCopy.pickNewNote, style: AuroraType.meta),
          ],
        ),
      ),
    );
  }
}

class _ContactRow extends StatelessWidget {
  const _ContactRow({required this.contact, required this.onTap});

  final EmergencyContact contact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final title = ContactPresenter.title(contact);
    return AuroraPressable(
      onTap: onTap,
      semanticLabel: title,
      enforceTouchTarget: true,
      child: Padding(
        padding: a.all(AuroraSpacing.space6),
        child: Row(
          children: [
            ContractorAvatar(
              initials: ContactPresenter.initials(title),
              pinned: contact.isFavorite,
            ),
            SizedBox(width: a.of(AuroraSpacing.space6)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AuroraType.rowTitle,
                  ),
                  SizedBox(height: a.of(AuroraSpacing.space1)),
                  Text(
                    ContactPresenter.meta(contact),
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
    );
  }
}
