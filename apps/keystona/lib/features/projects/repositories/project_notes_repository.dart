import '../models/project_journal_note.dart';

/// Data access for a project's notes (journal). Soft delete / restore are
/// plain `deleted_at` updates. Note photos are read through
/// `ProjectPhotosRepository.photosByNote`.
abstract interface class ProjectNotesRepository {
  /// Notes not deleted: pinned first, then newest note date, then newest
  /// created.
  Future<List<ProjectJournalNote>> listNotes(String projectId);

  /// Adds a note. [noteKind] is 'note' | 'decided' | 'follow_up'
  /// ([ProjectNoteKinds]); [noteDate] defaults to today.
  Future<ProjectJournalNote> addNote(
    String projectId, {
    required String content,
    String? title,
    String noteKind = 'note',
    DateTime? noteDate,
    String? phaseId,
    String? contactId,
    String? documentId,
    bool isPinned = false,
  });

  /// Updates the given columns (never `id`, `user_id`, `project_id`).
  Future<ProjectJournalNote> updateNote(
    String noteId,
    Map<String, dynamic> data,
  );

  Future<ProjectJournalNote> setPinned(String noteId, bool pinned);

  /// Resolves (or reopens) a follow-up: sets / clears `follow_up_done_at`.
  Future<ProjectJournalNote> setFollowUpDone(String noteId, bool done);

  Future<void> softDeleteNote(String noteId);

  /// Undo of [softDeleteNote].
  Future<ProjectJournalNote> restoreNote(String noteId);
}
