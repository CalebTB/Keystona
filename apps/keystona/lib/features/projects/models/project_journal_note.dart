// ignore_for_file: invalid_annotation_target
import 'package:freezed_annotation/freezed_annotation.dart';

part 'project_journal_note.freezed.dart';
part 'project_journal_note.g.dart';

/// A plain-text journal/note attached to a project.
@freezed
abstract class ProjectJournalNote with _$ProjectJournalNote {
  const factory ProjectJournalNote({
    required String id,
    required String projectId,
    String? phaseId,
    required String userId,
    String? title,
    required String content,
    required DateTime noteDate,

    /// 'note' | 'decided' | 'follow_up' ([ProjectNoteKinds]).
    @Default('note') String noteKind,
    @Default(false) bool isPinned,

    /// When a follow-up was resolved (null = still open).
    DateTime? followUpDoneAt,

    /// The contractor (emergency contact) this note links to.
    String? contactId,

    /// The document this note links to.
    String? documentId,
    required DateTime createdAt,
    required DateTime updatedAt,
    DateTime? deletedAt,
  }) = _ProjectJournalNote;

  factory ProjectJournalNote.fromJson(Map<String, dynamic> json) =>
      _$ProjectJournalNoteFromJson(json);
}

abstract final class ProjectNoteKinds {
  static const note = 'note';
  static const decided = 'decided';
  static const followUp = 'follow_up';

  static const all = [
    (value: note, label: 'Note'),
    (value: decided, label: 'Decided'),
    (value: followUp, label: 'Follow up'),
  ];

  static String labelFor(String value) => all
      .firstWhere((k) => k.value == value, orElse: () => all.first)
      .label;

  /// Next kind when the composer's kind button is tapped.
  static String next(String value) => switch (value) {
        note => decided,
        decided => followUp,
        _ => note,
      };
}
