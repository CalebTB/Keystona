import 'package:flutter/material.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_projects_people_docs.dart';
import '../../../core/widgets/aurora/aurora_chip.dart';
import '../../../core/widgets/aurora/aurora_select_field.dart';
import '../../../core/widgets/aurora/aurora_sheet.dart';
import '../../../core/widgets/aurora/aurora_text_field.dart';
import '../../../core/widgets/aurora/aurora_toggle_row.dart';
import '../models/project_journal_note.dart';
import '../models/project_phase.dart';
import '../notes_copy.dart';
import 'projdoc_sheet.dart';
import 'projdoc_sheet_frame.dart';
import 'invalid_save_target.dart';
import 'projdoc_text_action.dart';
import '../../../core/widgets/aurora/aurora_button.dart';

/// A thing a note can point at: an id and the name shown for it.
class NoteOption {
  const NoteOption(this.id, this.label);

  final String id;
  final String label;
}

/// Edits one note: title, text, kind, phase, the contractor and document it
/// points at, and whether it is pinned. Delete is offered here.
abstract final class NoteEditSheet {
  /// [onSave] receives snake_case columns and [onDelete] runs the delete; both
  /// return false after showing their own error, which keeps the sheet open.
  static Future<void> show(
    BuildContext context, {
    required ProjectJournalNote note,
    required List<ProjectPhase> phases,
    required List<NoteOption> contractors,
    required List<NoteOption> documents,
    required Future<bool> Function(Map<String, dynamic> values) onSave,
    required Future<bool> Function() onDelete,
  }) {
    return ProjdocSheet.show<void>(
      context,
      builder: (sheetContext) => _Body(
        note: note,
        phases: phases,
        contractors: contractors,
        documents: documents,
        onSave: onSave,
        onDelete: onDelete,
        onClose: () => Navigator.of(sheetContext).pop(),
      ),
    );
  }
}

class _Body extends StatefulWidget {
  const _Body({
    required this.note,
    required this.phases,
    required this.contractors,
    required this.documents,
    required this.onSave,
    required this.onDelete,
    required this.onClose,
  });

  final ProjectJournalNote note;
  final List<ProjectPhase> phases;
  final List<NoteOption> contractors;
  final List<NoteOption> documents;
  final Future<bool> Function(Map<String, dynamic>) onSave;
  final Future<bool> Function() onDelete;
  final VoidCallback onClose;

  @override
  State<_Body> createState() => _BodyState();
}

class _BodyState extends State<_Body> {
  late final _title = TextEditingController(text: widget.note.title);
  late final _content = TextEditingController(text: widget.note.content);
  late String _kind = widget.note.noteKind;
  late String? _phaseId = widget.note.phaseId;
  late String? _contactId = widget.note.contactId;
  late String? _documentId = widget.note.documentId;
  late bool _pinned = widget.note.isPinned;
  bool _busy = false;
  SaveStatus _status = SaveStatus.idle;
  final _formKey = GlobalKey<FormState>();
  final _bodySlot = InvalidSaveSlot();
  bool _tried = false;

  @override
  void dispose() {
    _title.dispose();
    _content.dispose();
    _bodySlot.dispose();
    super.dispose();
  }

  bool get _valid => _content.text.trim().isNotEmpty;

  bool get _canTap => !_busy && _status != SaveStatus.saving;

  Future<void> _run(Future<bool> Function() action) async {
    setState(() => _busy = true);
    final done = await action();
    if (!mounted) return;
    if (done) {
      widget.onClose();
    } else {
      setState(() => _busy = false);
    }
  }

  /// A6: Save was tapped with an empty note. Show the error, then shake and
  /// scroll to the field. Nothing is saved.
  void _rejectSave() {
    setState(() => _tried = true);
    _formKey.currentState?.validate();
    _bodySlot.reveal(context);
  }

  Future<void> _save() async {
    if (!_valid) return _rejectSave();
    try {
      await runSave(
        context,
        onStatus: (s) {
          if (mounted) setState(() => _status = s);
        },
        save: () async {
          final title = _title.text.trim();
          final saved = await widget.onSave({
            'title': title.isEmpty ? null : title,
            'content': _content.text.trim(),
            'note_kind': _kind,
            'phase_id': _phaseId,
            'contact_id': _contactId,
            'document_id': _documentId,
            'is_pinned': _pinned,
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

  Future<String?> _choose(String title, List<NoteOption> options) async {
    final index = await AuroraSheet.actionSheet(
      context,
      title: title,
      cancelLabel: NotesCopy.cancel,
      actions: [
        for (final o in options) AuroraSheetAction(label: o.label),
        const AuroraSheetAction(label: NotesCopy.none),
      ],
    );
    if (index == null) return null;
    return index < options.length ? options[index].id : '';
  }

  String _label(List<NoteOption> options, String? id) {
    for (final o in options) {
      if (o.id == id) return o.label;
    }
    return NotesCopy.none;
  }

  Widget _select(
    String label,
    List<NoteOption> options,
    String? value,
    ValueChanged<String?> onChanged,
  ) {
    return AuroraSelectField(
      label: label,
      value: _label(options, value),
      onTap: () async {
        final picked = await _choose(label, options);
        if (picked != null) onChanged(picked.isEmpty ? null : picked);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final gap = SizedBox(height: a.of(AuroraSpacing.space7));
    final phaseOptions = [
      for (final p in widget.phases) NoteOption(p.id, p.name),
    ];
    return ProjdocSheetFrame(
      title: NotesCopy.editTitle,
      cancelLabel: NotesCopy.cancel,
      onCancel: widget.onClose,
      saveLabel: NotesCopy.save,
      onSave: _canTap ? _save : null,
      status: _status,
      child: Form(
        key: _formKey,
        autovalidateMode: _tried
            ? AutovalidateMode.onUserInteraction
            : AutovalidateMode.disabled,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AuroraTextField(label: NotesCopy.fieldTitle, controller: _title),
            gap,
            InvalidSaveTarget(
              slot: _bodySlot,
              child: AuroraTextField(
                label: NotesCopy.fieldBody,
                controller: _content,
                required: true,
                maxLines: AuroraPeopleSizes.editorLines,
                maxLength: AuroraPeopleSizes.noteBodyMax,
                validator: (t) =>
                    (t ?? '').trim().isEmpty ? NotesCopy.addNote : null,
                onChanged: (_) => setState(() {}),
              ),
            ),
            gap,
            Wrap(
              spacing: a.of(AuroraSpacing.space3),
              runSpacing: a.of(AuroraSpacing.space3),
              children: [
                for (final k in ProjectNoteKinds.all)
                  FilterPill(
                    label: k.label,
                    selected: _kind == k.value,
                    onTap: () => setState(() => _kind = k.value),
                  ),
              ],
            ),
            gap,
            _select(
              NotesCopy.fieldPhase,
              phaseOptions,
              _phaseId,
              (v) => setState(() => _phaseId = v),
            ),
            gap,
            _select(
              NotesCopy.fieldContractor,
              widget.contractors,
              _contactId,
              (v) => setState(() => _contactId = v),
            ),
            gap,
            _select(
              NotesCopy.fieldDocument,
              widget.documents,
              _documentId,
              (v) => setState(() => _documentId = v),
            ),
            gap,
            AuroraToggleRow(
              label: NotesCopy.pinField,
              helperText: _pinned ? NotesCopy.pinOn : NotesCopy.pinOff,
              value: _pinned,
              onChanged: (v) => setState(() => _pinned = v),
            ),
            SizedBox(height: a.of(AuroraSpacing.space10)),
            Center(
              child: ProjdocTextAction(
                label: NotesCopy.delete,
                color: AuroraColors.coralDeep,
                onTap: _busy ? null : () => _run(widget.onDelete),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
