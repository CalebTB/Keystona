import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/project.dart';
import '../models/project_journal_note.dart';
import '../models/project_phase.dart';
import '../services/project_status_service.dart';
import 'project_notes_repository_provider.dart';
import 'project_phases_repository_provider.dart';
import 'projects_repository_provider.dart';

part 'photo_context_provider.g.dart';

/// The project the photos belong to (name, dates, cover).
@riverpod
Future<Project?> photoProject(Ref ref, String projectId) =>
    ref.watch(projectsRepositoryProvider).getProject(projectId);

/// Live phases of the project, in order (the grid sections).
@riverpod
Future<List<ProjectPhase>> photoPhases(Ref ref, String projectId) async {
  final all = await ref.watch(projectPhasesRepositoryProvider).listPhases(projectId);
  return ProjectStatusService.live(all);
}

/// Journal notes, read only to title the timeline days.
@riverpod
Future<List<ProjectJournalNote>> photoDayNotes(Ref ref, String projectId) =>
    ref.watch(projectNotesRepositoryProvider).listNotes(projectId);
