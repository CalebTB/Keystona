import 'package:flutter/material.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_projects_people_docs.dart';
import '../../../core/theme/aurora_radius.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_sizes.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';
import '../../../core/widgets/aurora/aurora_chip.dart';
import '../../../core/widgets/aurora/aurora_pressable.dart';
import '../models/project_journal_note.dart';
import '../models/project_photo.dart';
import '../notes_copy.dart';
import '../presenters/note_presenter.dart';
import '../presenters/projdoc_format.dart';
import 'note_kind_pill.dart';
import 'note_link_chip.dart';
import 'note_phase_chip.dart';
import 'note_photo_thumbs.dart';
import 'projdoc_text_action.dart';

/// A chip that opens something a note points at.
class NoteLinkData {
  const NoteLinkData(this.label, this.onTap);

  final String label;
  final VoidCallback onTap;
}

/// One note: date and kind, the title, a two-line body that opens on tap,
/// photos, the phase and links. Decided and follow-up notes carry a colored
/// left rule. An open card also offers Pin, Mark done (follow-ups) and Edit.
class NoteCard extends StatelessWidget {
  const NoteCard({
    super.key,
    required this.note,
    required this.expanded,
    required this.onToggle,
    required this.onEdit,
    required this.onPin,
    required this.onToggleDone,
    this.phaseName,
    this.phaseStatus = 'planning',
    this.photos = const [],
    this.links = const [],
  });

  final ProjectJournalNote note;
  final bool expanded;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onPin;
  final VoidCallback onToggleDone;
  final String? phaseName;
  final String phaseStatus;
  final List<ProjectPhoto> photos;
  final List<NoteLinkData> links;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final accent = NotePresenter.accentFor(note.noteKind);
    final body = NotePresenter.bodyUnderTitle(note);
    final done = note.followUpDoneAt != null;
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        borderRadius: AuroraRadius.xl,
        border: Border.all(
          color: AuroraColors.inkBorder,
          width: AuroraBorders.regular,
        ),
      ),
      child: ClipRRect(
        borderRadius: AuroraRadius.xl,
        child: Container(
          decoration: BoxDecoration(
            border: accent == null
                ? null
                : Border(
                    left: BorderSide(
                      color: accent,
                      width: AuroraPeopleSizes.noteAccent,
                    ),
                  ),
          ),
          padding: a.all(AuroraSpacing.space6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AuroraPressable(
                onTap: onToggle,
                selected: expanded,
                semanticLabel: NotePresenter.displayTitle(note),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Head(note: note, done: done),
                    SizedBox(height: a.of(AuroraSpacing.space3)),
                    Text(
                      NotePresenter.displayTitle(note),
                      style: AuroraPeopleType.cardTitle.copyWith(
                        decoration: done ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    if (body != null) ...[
                      SizedBox(height: a.of(AuroraSpacing.space2)),
                      Text(
                        body,
                        maxLines: expanded ? null : AuroraPeopleSizes.noteBodyLines,
                        overflow:
                            expanded ? TextOverflow.visible : TextOverflow.ellipsis,
                        style: AuroraPeopleType.noteBody,
                      ),
                    ],
                  ],
                ),
              ),
              if (photos.isNotEmpty) ...[
                SizedBox(height: a.of(AuroraSpacing.space5)),
                NotePhotoThumbs(photos: photos),
              ],
              if (phaseName != null || links.isNotEmpty) ...[
                SizedBox(height: a.of(AuroraSpacing.space5)),
                Wrap(
                  spacing: a.of(AuroraSpacing.space3),
                  runSpacing: a.of(AuroraSpacing.space3),
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (phaseName != null)
                      NotePhaseChip(name: phaseName!, status: phaseStatus),
                    for (final l in links)
                      NoteLinkChip(label: l.label, onTap: l.onTap),
                  ],
                ),
              ],
              if (expanded) ...[
                SizedBox(height: a.of(AuroraSpacing.space3)),
                Wrap(
                  spacing: a.of(AuroraSpacing.space8),
                  children: [
                    ProjdocTextAction(
                      label: note.isPinned ? NotesCopy.unpin : NotesCopy.pin,
                      onTap: onPin,
                    ),
                    if (note.noteKind == ProjectNoteKinds.followUp)
                      ProjdocTextAction(
                        label: done ? NotesCopy.reopen : NotesCopy.markDone,
                        onTap: onToggleDone,
                      ),
                    ProjdocTextAction(label: NotesCopy.edit, onTap: onEdit),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Head extends StatelessWidget {
  const _Head({required this.note, required this.done});

  final ProjectJournalNote note;
  final bool done;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Wrap(
      spacing: a.of(AuroraSpacing.space3),
      runSpacing: a.of(AuroraSpacing.space1),
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(ProjdocFormat.shortDate(note.noteDate), style: AuroraType.meta),
        if (done)
          StatusChip.done(label: NotesCopy.followUpDone)
        else
          NoteKindPill(kind: note.noteKind),
        if (note.isPinned)
          Text(
            '· ${NotesCopy.pinned}',
            style: AuroraType.labelSm.copyWith(
              color: AuroraColors.cobalt,
              fontWeight: FontWeight.w700,
            ),
          ),
      ],
    );
  }
}
