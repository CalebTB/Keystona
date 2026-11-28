import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/project_journal_note.dart';
import '../models/project_photo.dart';
import '../repositories/project_notes_repository.dart';
import 'project_notes_repository_provider.dart';
import 'project_photos_repository_provider.dart';

part 'project_journal_provider.g.dart';

/// Notes of one project: pinned first, then newest, with optimistic writes.
///
/// A failed write puts the old list back and rethrows; the screen shows the
/// snackbar. Delete is a soft delete; Undo restores it.
@riverpod
class ProjectJournalNotifier extends _$ProjectJournalNotifier {
  @override
  Future<List<ProjectJournalNote>> build(String projectId) =>
      ref.watch(projectNotesRepositoryProvider).listNotes(projectId);

  ProjectNotesRepository get _repo => ref.read(projectNotesRepositoryProvider);

  /// Pull-to-refresh and retry; the old list stays while loading.
  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }

  /// Same order the repository returns: pinned, newest note date, newest.
  static List<ProjectJournalNote> ordered(List<ProjectJournalNote> notes) =>
      [...notes]..sort((a, b) {
        if (a.isPinned != b.isPinned) return a.isPinned ? -1 : 1;
        final byDate = b.noteDate.compareTo(a.noteDate);
        return byDate != 0 ? byDate : b.createdAt.compareTo(a.createdAt);
      });

  /// Null once the provider is disposed: a write that finishes after its
  /// screen left must not touch `state` (Riverpod 3.4 throws).
  List<ProjectJournalNote>? get _value => ref.mounted ? state.value : null;

  void _set(List<ProjectJournalNote> notes) {
    if (ref.mounted) state = AsyncData(ordered(notes));
  }

  /// Adds a note and returns it.
  Future<ProjectJournalNote> add({
    required String content,
    String? title,
    String noteKind = ProjectNoteKinds.note,
    String? phaseId,
    String? contactId,
    String? documentId,
    bool isPinned = false,
  }) async {
    final created = await _repo.addNote(
      projectId,
      content: content,
      title: title,
      noteKind: noteKind,
      phaseId: phaseId,
      contactId: contactId,
      documentId: documentId,
      isPinned: isPinned,
    );
    _set([created, ...?_value]);
    return created;
  }

  /// Saves the given columns (snake_case) of a note.
  Future<ProjectJournalNote> edit(String id, Map<String, dynamic> data) async {
    final saved = await _repo.updateNote(id, data);
    _replace(saved);
    return saved;
  }

  void _replace(ProjectJournalNote saved) => _set([
    for (final n in _value ?? const <ProjectJournalNote>[])
      if (n.id == saved.id) saved else n,
  ]);

  Future<void> _optimistic(
    List<ProjectJournalNote> Function(List<ProjectJournalNote>) change,
    Future<ProjectJournalNote> Function() write,
  ) async {
    final before = _value;
    if (before == null) {
      _replace(await write());
      return;
    }
    _set(change(before));
    try {
      _replace(await write());
    } catch (_) {
      if (ref.mounted) state = AsyncData(before);
      rethrow;
    }
  }

  Future<void> setPinned(String id, bool pinned) => _optimistic(
    (l) => [
      for (final n in l)
        if (n.id == id) n.copyWith(isPinned: pinned) else n,
    ],
    () => _repo.setPinned(id, pinned),
  );

  Future<void> setFollowUpDone(String id, bool done) => _optimistic(
    (l) => [
      for (final n in l)
        if (n.id == id)
          n.copyWith(followUpDoneAt: done ? DateTime.now() : null)
        else
          n,
    ],
    () => _repo.setFollowUpDone(id, done),
  );

  /// Soft deletes a note; returns it for Undo.
  Future<ProjectJournalNote> delete(String id) async {
    final before = _value;
    final note = before?.where((n) => n.id == id).firstOrNull;
    if (before == null || note == null) {
      throw StateError('Note is not loaded.');
    }
    _set([
      for (final n in before)
        if (n.id != id) n,
    ]);
    try {
      await _repo.softDeleteNote(id);
    } catch (_) {
      if (ref.mounted) state = AsyncData(before);
      rethrow;
    }
    return note;
  }

  /// Undo of [delete].
  Future<void> restore(String id) async {
    final back = await _repo.restoreNote(id);
    _set([...?_value, back]);
  }
}

/// Photos attached to notes: note id -> photos (thumbnails signed).
@riverpod
Future<Map<String, List<ProjectPhoto>>> notePhotos(Ref ref, String projectId) =>
    ref.watch(projectPhotosRepositoryProvider).photosByNote(projectId);
