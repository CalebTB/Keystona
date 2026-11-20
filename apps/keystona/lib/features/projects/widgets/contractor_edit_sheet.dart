import 'package:flutter/material.dart';

import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/widgets/aurora/aurora_select_field.dart';
import '../../../core/widgets/aurora/aurora_sheet.dart';
import '../../../core/widgets/aurora/aurora_text_field.dart';
import '../contractors_copy.dart';
import '../models/project_contractor.dart';
import '../models/project_phase.dart';
import '../presenters/projdoc_format.dart';
import 'projdoc_date_field.dart';
import 'projdoc_sheet.dart';
import 'projdoc_sheet_frame.dart';
import '../../../core/widgets/aurora/aurora_button.dart';

/// Saves the columns (snake_case) the sheet collected. Returns false after
/// showing its own error, which keeps the sheet open.
typedef ContractorSave = Future<bool> Function(Map<String, dynamic> values);

/// Edit a contractor's place on this project: what they do, their phase,
/// contract, site info, paperwork dates and a private review.
abstract final class ContractorEditSheet {
  static Future<void> show(
    BuildContext context, {
    required ProjectContractor contractor,
    required List<ProjectPhase> phases,
    required ContractorSave onSave,
  }) {
    return ProjdocSheet.show<void>(
      context,
      builder: (sheetContext) => _EditBody(
        contractor: contractor,
        phases: phases,
        onSave: onSave,
        onClose: () => Navigator.of(sheetContext).pop(),
      ),
    );
  }
}

class _EditBody extends StatefulWidget {
  const _EditBody({
    required this.contractor,
    required this.phases,
    required this.onSave,
    required this.onClose,
  });

  final ProjectContractor contractor;
  final List<ProjectPhase> phases;
  final ContractorSave onSave;
  final VoidCallback onClose;

  @override
  State<_EditBody> createState() => _EditBodyState();
}

class _EditBodyState extends State<_EditBody> {
  late final _role = TextEditingController(text: widget.contractor.role);
  late final _amount = TextEditingController(
    text: ProjdocFormat.moneyField(widget.contractor.contractAmount),
  );
  late final _found = TextEditingController(text: widget.contractor.foundVia);
  late final _days = TextEditingController(text: widget.contractor.siteDays);
  late final _hours = TextEditingController(text: widget.contractor.siteHours);
  late final _notes = TextEditingController(text: widget.contractor.siteNotes);
  late final _review = TextEditingController(
    text: widget.contractor.reviewNotes,
  );
  late String? _phaseId = widget.contractor.phaseId;
  late DateTime? _insurance = widget.contractor.insuranceExpiresOn;
  late DateTime? _license = widget.contractor.licenseCheckedOn;
  SaveStatus _status = SaveStatus.idle;

  @override
  void dispose() {
    for (final c in [_role, _amount, _found, _days, _hours, _notes, _review]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _text(TextEditingController c) {
    final t = c.text.trim();
    return t.isEmpty ? null : t;
  }

  String get _phaseName {
    for (final p in widget.phases) {
      if (p.id == _phaseId) return p.name;
    }
    return ContractorsCopy.noPhaseOption;
  }

  Future<void> _pickPhase() async {
    final index = await AuroraSheet.actionSheet(
      context,
      title: ContractorsCopy.phase,
      cancelLabel: ContractorsCopy.cancel,
      actions: [
        for (final p in widget.phases) AuroraSheetAction(label: p.name),
        const AuroraSheetAction(label: ContractorsCopy.noPhaseOption),
      ],
    );
    if (index == null) return;
    setState(() {
      _phaseId = index < widget.phases.length ? widget.phases[index].id : null;
    });
  }

  Future<void> _save() async {
    try {
      await runSave(
        context,
        onStatus: (s) {
          if (mounted) setState(() => _status = s);
        },
        save: () async {
          final saved = await widget.onSave({
            'role': _text(_role),
            'phase_id': _phaseId,
            'contract_amount': ProjdocFormat.parseMoney(_amount.text),
            'found_via': _text(_found),
            'site_days': _text(_days),
            'site_hours': _text(_hours),
            'site_notes': _text(_notes),
            'insurance_expires_on': _insurance,
            'license_checked_on': _license,
            'review_notes': _text(_review),
          });
          if (!saved) throw StateError('save rejected');
          return SaveOutcome.saved;
        },
        onDone: widget.onClose,
      );
    } catch (_) {
      // The owner already showed its error.
    }
  }

  @override
  Widget build(BuildContext context) {
    final gap = SizedBox(height: context.aurora.of(AuroraSpacing.space7));
    return ProjdocSheetFrame(
      title: ContractorsCopy.editTitle,
      cancelLabel: ContractorsCopy.cancel,
      onCancel: widget.onClose,
      saveLabel: ContractorsCopy.save,
      onSave: _status == SaveStatus.saving ? null : _save,
      status: _status,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AuroraTextField(
            label: ContractorsCopy.role,
            controller: _role,
            hintText: ContractorsCopy.roleHint,
          ),
          gap,
          AuroraSelectField(
            label: ContractorsCopy.phase,
            value: _phaseName,
            onTap: _pickPhase,
          ),
          gap,
          AuroraTextField(
            label: ContractorsCopy.contractAmount,
            controller: _amount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
          gap,
          AuroraTextField(
            label: ContractorsCopy.found,
            controller: _found,
            hintText: ContractorsCopy.foundHint,
          ),
          gap,
          AuroraTextField(
            label: ContractorsCopy.siteDays,
            controller: _days,
            hintText: ContractorsCopy.siteDaysHint,
          ),
          gap,
          AuroraTextField(
            label: ContractorsCopy.siteHours,
            controller: _hours,
            hintText: ContractorsCopy.siteHoursHint,
          ),
          gap,
          AuroraTextField(
            label: ContractorsCopy.siteNotesLabel,
            controller: _notes,
            hintText: ContractorsCopy.siteNotesHint,
            maxLines: 3,
          ),
          gap,
          ProjdocDateField(
            label: ContractorsCopy.insuranceUntil,
            value: _insurance,
            onChanged: (d) => setState(() => _insurance = d),
            onClear: () => setState(() => _insurance = null),
            clearLabel: ContractorsCopy.clearDate,
          ),
          gap,
          ProjdocDateField(
            label: ContractorsCopy.licenseOn,
            value: _license,
            onChanged: (d) => setState(() => _license = d),
            onClear: () => setState(() => _license = null),
            clearLabel: ContractorsCopy.clearDate,
          ),
          gap,
          AuroraTextField(
            label: ContractorsCopy.reviewNotes,
            controller: _review,
            hintText: ContractorsCopy.reviewHint,
            maxLines: 3,
          ),
        ],
      ),
    );
  }
}
