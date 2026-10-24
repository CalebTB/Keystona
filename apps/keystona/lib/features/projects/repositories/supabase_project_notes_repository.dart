import '../models/project_journal_note.dart';
import '../services/project_plan_service.dart';
import 'project_notes_repository.dart';
import 'projects_columns.dart';
import 'projects_supabase_context.dart';
import 'write_map.dart';

class SupabaseProjectNotesRepository implements ProjectNotesRepository {
  SupabaseProjectNotesRepository(this._ctx);

  final ProjectsContext _ctx;

  @override
  Future<List<ProjectJournalNote>> listNotes(String projectId) async {
    final rows = await _ctx.client
        .from('project_journal_notes')
        .select(ProjectsColumns.note)
        .eq('project_id', projectId)
        .isFilter('deleted_at', null)
        .order('is_pinned', ascending: false)
        .order('note_date', ascending: false)
        .order('created_at', ascending: false);
    return ProjectsContext.rows(rows)
        .map(ProjectJournalNote.fromJson)
        .toList();
  }

  @override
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
  }) async {
    final row = await _ctx.client
        .from('project_journal_notes')
        .insert(normalizeWrite({
          'project_id': projectId,
          'user_id': _ctx.userId(),
          'content': content,
          'title': title,
          'note_kind': noteKind,
          'note_date': noteDate ?? ProjectPlanService.dateOnly(DateTime.now()),
          'phase_id': phaseId,
          'contact_id': contactId,
          'document_id': documentId,
          'is_pinned': isPinned,
        }))
        .select(ProjectsColumns.note)
        .single();
    return ProjectJournalNote.fromJson(row);
  }

  static const _protected = {'id', 'user_id', 'project_id'};

  @override
  Future<ProjectJournalNote> updateNote(
    String noteId,
    Map<String, dynamic> data,
  ) async {
    final row = await _ctx.client
        .from('project_journal_notes')
        .update(normalizeWrite({
          for (final e in data.entries)
            if (!_protected.contains(e.key)) e.key: e.value,
        }))
        .eq('id', noteId)
        .select(ProjectsColumns.note)
        .single();
    return ProjectJournalNote.fromJson(row);
  }

  @override
  Future<ProjectJournalNote> setPinned(String noteId, bool pinned) =>
      updateNote(noteId, {'is_pinned': pinned});

  @override
  Future<ProjectJournalNote> setFollowUpDone(String noteId, bool done) =>
      updateNote(noteId, {'follow_up_done_at': done ? DateTime.now() : null});

  @override
  Future<void> softDeleteNote(String noteId) async {
    await _ctx.client
        .from('project_journal_notes')
        .update({'deleted_at': DateTime.now().toUtc().toIso8601String()})
        .eq('id', noteId);
  }

  @override
  Future<ProjectJournalNote> restoreNote(String noteId) async {
    final row = await _ctx.client
        .from('project_journal_notes')
        .update({'deleted_at': null})
        .eq('id', noteId)
        .select(ProjectsColumns.note)
        .single();
    return ProjectJournalNote.fromJson(row);
  }
}
