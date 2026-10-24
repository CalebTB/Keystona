import 'package:flutter/painting.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_projects_people_docs.dart';
import '../models/project_journal_note.dart';
import 'projdoc_format.dart';

/// The filter chips of ProjectNotes.
enum NoteFilter { all, decisions, followUp, photos }

/// Pure rules for the notes list and the composer.
abstract final class NotePresenter {
  static int decisions(Iterable<ProjectJournalNote> notes) =>
      notes.where((n) => n.noteKind == ProjectNoteKinds.decided).length;

  /// Follow-ups still open (resolved ones no longer need attention).
  static int openFollowUps(Iterable<ProjectJournalNote> notes) => notes
      .where(
        (n) => n.noteKind == ProjectNoteKinds.followUp && n.followUpDoneAt == null,
      )
      .length;

  static List<ProjectJournalNote> filtered(
    List<ProjectJournalNote> notes,
    NoteFilter filter,
    Set<String> notesWithPhotos,
  ) =>
      switch (filter) {
        NoteFilter.all => notes,
        NoteFilter.decisions => [
            for (final n in notes)
              if (n.noteKind == ProjectNoteKinds.decided) n,
          ],
        NoteFilter.followUp => [
            for (final n in notes)
              if (n.noteKind == ProjectNoteKinds.followUp) n,
          ],
        NoteFilter.photos => [
            for (final n in notes)
              if (notesWithPhotos.contains(n.id)) n,
          ],
      };

  /// The composer's single field becomes title + body: the first sentence
  /// (or line) is the title, the rest the body. A one-sentence post keeps it
  /// as the body only when it is long, so a short post is "title only".
  static ({String? title, String content}) split(String text) {
    final t = text.trim();
    final match = RegExp(r'^[^.\n]+[.\n]?').firstMatch(t);
    final first = match?.group(0)?.trim() ?? t;
    final cut = first.length > AuroraPeopleSizes.noteTitleMax
        ? first.substring(0, AuroraPeopleSizes.noteTitleMax).trimRight()
        : first;
    final title = cut.endsWith('.') ? cut.substring(0, cut.length - 1) : cut;
    final rest = t.substring(first.length).trim();
    if (rest.isEmpty && first.length <= AuroraPeopleSizes.noteTitleMax) {
      return (title: title, content: t);
    }
    return (title: title, content: rest.isEmpty ? t : rest);
  }

  /// The note's title, else the first line of its text.
  static String displayTitle(ProjectJournalNote n) {
    final title = n.title?.trim();
    if (title != null && title.isNotEmpty) return title;
    return split(n.content).title ?? n.content.trim();
  }

  /// The text under the title; null when it would only repeat the title.
  static String? bodyUnderTitle(ProjectJournalNote n) {
    final body = n.content.trim();
    final title = n.title?.trim();
    if (title == null || title.isEmpty) {
      final shown = split(n.content);
      return shown.content == n.content.trim() && shown.title == body
          ? null
          : shown.content;
    }
    return body.isEmpty || body == title ? null : body;
  }

  /// `OCT 1 · FOLLOW UP` (the kind word is left out for a plain note).
  static String tileLabel(ProjectJournalNote n) {
    final date = ProjdocFormat.shortDate(n.noteDate);
    if (n.noteKind == ProjectNoteKinds.note) return date;
    return '$date · ${ProjectNoteKinds.labelFor(n.noteKind).toUpperCase()}';
  }

  /// The left rule of a decided or follow-up note.
  static Color? accentFor(String kind) => switch (kind) {
        ProjectNoteKinds.decided => AuroraColors.limeDeep,
        ProjectNoteKinds.followUp => AuroraColors.amber,
        _ => null,
      };

  /// `8 · "TILE DELIVERED, 2 BOXES SHORT" · OCT 1`: the count and the first
  /// note (pinned, else newest). Null when there are none.
  static String? panelSummary(List<ProjectJournalNote> notes) {
    if (notes.isEmpty) return null;
    final first = notes.first;
    return '${notes.length} · "${displayTitle(first).toUpperCase()}" · '
        '${ProjdocFormat.shortDate(first.noteDate)}';
  }
}
