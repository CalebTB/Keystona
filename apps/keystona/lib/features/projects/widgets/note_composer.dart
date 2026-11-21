import 'dart:io';

import 'package:flutter/material.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_projects_people_docs.dart';
import '../../../core/theme/aurora_radius.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_sizes.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';
import '../../../core/widgets/aurora/aurora_button.dart';
import '../../../core/widgets/aurora/aurora_field_chrome.dart';
import '../../../core/widgets/aurora/aurora_pressable.dart';
import '../../../core/widgets/aurora/aurora_sheet.dart';
import '../../../core/widgets/photo_picker.dart';
import '../models/project_journal_note.dart';
import '../models/project_phase.dart';
import '../notes_copy.dart';
import 'invalid_save_target.dart';

/// What the composer collected for one post.
class NoteDraft {
  const NoteDraft({
    required this.text,
    required this.kind,
    required this.phaseId,
    required this.photos,
  });

  final String text;
  final String kind;
  final String? phaseId;
  final List<File> photos;
}

/// The quick composer at the top of Notes: one field, a photo button, the
/// kind (tap to cycle Note, Decided, Follow up), the phase, and Post.
class NoteComposer extends StatefulWidget {
  const NoteComposer({
    super.key,
    required this.phases,
    required this.defaultPhaseId,
    required this.onPost,
  });

  final List<ProjectPhase> phases;

  /// The phase chosen until the user picks another (the current phase).
  final String? defaultPhaseId;

  /// Returns true when the post was saved; the composer then clears.
  final Future<bool> Function(NoteDraft draft) onPost;

  @override
  State<NoteComposer> createState() => _NoteComposerState();
}

class _NoteComposerState extends State<NoteComposer> {
  final _text = TextEditingController();
  final List<File> _photos = [];
  String _kind = ProjectNoteKinds.note;
  String? _phaseId;
  bool _phaseTouched = false;
  SaveStatus _status = SaveStatus.idle;
  final _slot = InvalidSaveSlot();
  bool _showError = false;

  @override
  void dispose() {
    _text.dispose();
    _slot.dispose();
    super.dispose();
  }

  String? get _phase => _phaseTouched ? _phaseId : widget.defaultPhaseId;

  String get _phaseName {
    for (final p in widget.phases) {
      if (p.id == _phase) return p.name;
    }
    return NotesCopy.noPhase;
  }

  bool get _canPost => _status != SaveStatus.saving;

  Future<void> _pickPhoto() async {
    if (_photos.length >= AuroraPeopleSizes.maxNotePhotos) return;
    final file = await PhotoPicker.showPicker(context);
    if (file != null && mounted) setState(() => _photos.add(file));
  }

  Future<void> _pickPhase() async {
    final index = await AuroraSheet.actionSheet(
      context,
      title: NotesCopy.fieldPhase,
      cancelLabel: NotesCopy.cancel,
      actions: [
        for (final p in widget.phases) AuroraSheetAction(label: p.name),
        const AuroraSheetAction(label: NotesCopy.noPhase),
      ],
    );
    if (index == null || !mounted) return;
    setState(() {
      _phaseTouched = true;
      _phaseId = index < widget.phases.length ? widget.phases[index].id : null;
    });
  }

  Future<void> _post() async {
    if (_text.text.trim().isEmpty) {
      // A6: nothing to post. Outline the box, say why, shake it.
      setState(() => _showError = true);
      _slot.reveal(context);
      return;
    }
    try {
      await runSave(
        context,
        onStatus: (s) {
          if (mounted) setState(() => _status = s);
        },
        save: () async {
          final saved = await widget.onPost(
            NoteDraft(
              text: _text.text.trim(),
              kind: _kind,
              phaseId: _phase,
              photos: List.of(_photos),
            ),
          );
          if (!saved) throw StateError('save rejected');
          return SaveOutcome.saved;
        },
        onDone: () {
          if (!mounted) return;
          setState(() {
            _status = SaveStatus.idle;
            _text.clear();
            _photos.clear();
            _kind = ProjectNoteKinds.note;
          });
        },
      );
    } catch (_) {
      // The owner already showed its error.
    }
  }

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return InvalidSaveTarget(
      slot: _slot,
      child: Container(
        padding: a.all(AuroraSpacing.space6),
        decoration: BoxDecoration(
          borderRadius: AuroraRadius.xl,
          border: Border.all(
            color: _showError ? AuroraColors.coral : AuroraColors.inkBorder,
            width: AuroraBorders.regular,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: a.of(AuroraPeopleSizes.composerField),
              ),
              child: TextField(
                controller: _text,
                minLines: AuroraPeopleSizes.composerMinLines,
                maxLines: AuroraPeopleSizes.composerLines,
                maxLength: AuroraPeopleSizes.noteBodyMax,
                textCapitalization: TextCapitalization.sentences,
                style: AuroraType.input,
                onChanged: (_) => setState(() => _showError = false),
                decoration: InputDecoration(
                  isDense: true,
                  counterText: '',
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                  hintText: NotesCopy.composerHint,
                  hintStyle: AuroraType.input.copyWith(
                    color: AuroraColors.inkPlaceholder,
                  ),
                ),
              ),
            ),
            if (_showError) ...[
              SizedBox(height: a.of(AuroraSpacing.space2)),
              const AuroraFieldHelper(text: NotesCopy.addNote, isError: true),
            ],
            SizedBox(height: a.of(AuroraSpacing.space4)),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Wrap(
                    spacing: a.of(AuroraSpacing.space3),
                    runSpacing: a.of(AuroraSpacing.space3),
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      _PhotoButton(count: _photos.length, onTap: _pickPhoto),
                      _KindButton(
                        kind: _kind,
                        onTap: () => setState(
                          () => _kind = ProjectNoteKinds.next(_kind),
                        ),
                      ),
                      AuroraPressable(
                        onTap: _pickPhase,
                        semanticLabel: NotesCopy.changePhase,
                        enforceTouchTarget: true,
                        child: Text(
                          _phaseName.toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AuroraType.meta,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: a.of(AuroraSpacing.space4)),
                SaveButton(
                  label: NotesCopy.post,
                  onPressed: _canPost ? _post : null,
                  status: _status,
                  compact: true,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PhotoButton extends StatelessWidget {
  const _PhotoButton({required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return AuroraPressable(
      onTap: onTap,
      semanticLabel: count == 0
          ? NotesCopy.attachPhoto
          : '${NotesCopy.attachPhoto}, ${NotesCopy.photosQueued(count)}',
      enforceTouchTarget: true,
      child: Container(
        constraints: BoxConstraints(
          minHeight: a.of(AuroraSizes.buttonHeightSm),
          minWidth: a.of(AuroraSizes.buttonHeightSm),
        ),
        padding: a.symmetric(horizontal: AuroraSpacing.space3),
        decoration: BoxDecoration(
          borderRadius: AuroraRadius.tile,
          border: Border.all(
            color: AuroraColors.inkBorderStrong,
            width: AuroraBorders.regular,
          ),
        ),
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.photo_camera_outlined,
                size: a.of(AuroraIconSizes.md),
                color: AuroraColors.ink,
              ),
              if (count > 0) ...[
                SizedBox(width: a.of(AuroraSpacing.space2)),
                Text('$count', style: AuroraType.number),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _KindButton extends StatelessWidget {
  const _KindButton({required this.kind, required this.onTap});

  final String kind;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final (Color text, Color border) = switch (kind) {
      ProjectNoteKinds.decided => (
        AuroraColors.limeDeep,
        AuroraColors.limeDeep,
      ),
      ProjectNoteKinds.followUp => (AuroraColors.amberDeep, AuroraColors.amber),
      _ => (AuroraColors.inkSecondary, AuroraColors.inkBorderStrong),
    };
    return AuroraPressable(
      onTap: onTap,
      semanticLabel:
          '${NotesCopy.changeKind}, ${ProjectNoteKinds.labelFor(kind)}',
      enforceTouchTarget: true,
      child: Container(
        constraints: BoxConstraints(
          minHeight: a.of(AuroraSizes.buttonHeightSm),
        ),
        padding: a.symmetric(horizontal: AuroraSpacing.space5),
        decoration: BoxDecoration(
          borderRadius: AuroraRadius.tile,
          border: Border.all(color: border, width: AuroraBorders.regular),
        ),
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: Text(
            ProjectNoteKinds.labelFor(kind).toUpperCase(),
            style: AuroraType.labelSm.copyWith(
              color: text,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
