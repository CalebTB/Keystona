import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/photo_pair.dart';
import '../models/project.dart';
import '../models/project_budget_summary.dart';
import '../models/project_contractor.dart';
import '../models/project_payment.dart';
import '../models/project_phase.dart';
import '../models/project_photo.dart';
import '../models/project_step.dart';
import '../repositories/project_photos_repository.dart';
import '../services/project_status_service.dart';
import 'project_budget_repository_provider.dart';
import 'project_contractors_repository_provider.dart';
import 'project_detail_provider.dart';
import 'project_phases_repository_provider.dart';
import 'project_photos_repository_provider.dart';
import 'project_steps_repository_provider.dart';

part 'project_detail_data_provider.g.dart';

/// Everything the project detail shell shows next to the panels: phases for
/// the summary and tab count, the budget summary, the project's own next step
/// and the photo count.
class ProjectDetailData {
  const ProjectDetailData({
    required this.project,
    this.phases = const [],
    this.budget,
    this.nextStep,
    this.photoCount,
    this.coverUrl,
  });

  final Project project;
  final List<ProjectPhase> phases;
  final ProjectBudgetSummary? budget;

  /// Signed URL of the cover photo; null shows the blueprint grid.
  final String? coverUrl;

  /// The most urgent open step of this project (stored or derived).
  final NextStep? nextStep;

  /// Null when the count could not load (the tab shows no number).
  final int? photoCount;

  int get phaseCount => ProjectStatusService.counted(phases).length;
}

/// A before / after pair for the finished screen.
class DonePair {
  const DonePair({required this.before, required this.after, this.pairId});

  final ProjectPhoto before;
  final ProjectPhoto after;

  /// The saved pair, when there is one (opens the compare screen).
  final String? pairId;
}

/// Everything the finished screen shows.
class ProjectDoneData {
  const ProjectDoneData({
    required this.project,
    this.phases = const [],
    this.budget,
    this.contractors = const [],
    this.photoCount,
    this.pair,
  });

  final Project project;
  final List<ProjectPhase> phases;
  final ProjectBudgetSummary? budget;
  final List<ProjectContractor> contractors;
  final int? photoCount;
  final DonePair? pair;
}

/// Runs a secondary load: a failure leaves the fallback so one slow or
/// failing query never blanks the whole screen.
Future<T> safeLoad<T>(Future<T> Function() load, T fallback) async {
  try {
    return await load();
  } catch (_) {
    return fallback;
  }
}

@riverpod
Future<ProjectDetailData> projectDetailData(Ref ref, String projectId) async {
  // Watching the project provider means one invalidate refreshes both.
  final project = await ref.watch(projectDetailProvider(projectId).future);
  final phasesRepo = ref.watch(projectPhasesRepositoryProvider);
  final budgetRepo = ref.watch(projectBudgetRepositoryProvider);
  final stepsRepo = ref.watch(projectStepsRepositoryProvider);
  final contractorsRepo = ref.watch(projectContractorsRepositoryProvider);
  final photosRepo = ref.watch(projectPhotosRepositoryProvider);

  final phases = await safeLoad(
    () => phasesRepo.listPhases(projectId),
    const <ProjectPhase>[],
  );
  final results = await Future.wait<Object?>([
    safeLoad<ProjectBudgetSummary?>(() => budgetRepo.summary(projectId), null),
    safeLoad<List<ProjectStep>>(
      () => stepsRepo.listSteps(projectId),
      const <ProjectStep>[],
    ),
    safeLoad<List<ProjectContractor>>(
      () => contractorsRepo.listContractors(projectId),
      const <ProjectContractor>[],
    ),
    safeLoad<List<ProjectPayment>>(
      () => contractorsRepo.paymentsForProject(projectId),
      const <ProjectPayment>[],
    ),
    safeLoad<int?>(() => photosRepo.countPhotos(projectId), null),
  ]);
  final stored = results[1]! as List<ProjectStep>;
  final contractors = results[2]! as List<ProjectContractor>;
  final payments = results[3]! as List<ProjectPayment>;

  final today = DateTime.now();
  final ranked = ProjectStatusService.rank([
    ...ProjectStatusService.deriveSteps(
      project: project,
      phases: phases,
      today: today,
      payments: payments,
      contractorNames: {
        for (final c in contractors) c.id: c.contactCompany ?? c.contactName,
      },
    ),
    for (final s in stored)
      ProjectStatusService.fromStored(
        s,
        projectName: project.name,
        today: today,
      ),
  ]);

  return ProjectDetailData(
    project: project,
    phases: phases,
    budget: results[0] as ProjectBudgetSummary?,
    nextStep: ranked.isEmpty ? null : ranked.first,
    photoCount: results[4] as int?,
    coverUrl: await _coverUrl(photosRepo, project),
  );
}

Future<String?> _coverUrl(ProjectPhotosRepository repo, Project project) async {
  final path = project.coverPhotoPath;
  if (path == null) return null;
  final urls = await safeLoad<Map<String, String>>(
    () => repo.signUrls([path]),
    const <String, String>{},
  );
  return urls[path];
}

@riverpod
Future<ProjectDoneData> projectDoneData(Ref ref, String projectId) async {
  final project = await ref.watch(projectDetailProvider(projectId).future);
  final phasesRepo = ref.watch(projectPhasesRepositoryProvider);
  final budgetRepo = ref.watch(projectBudgetRepositoryProvider);
  final contractorsRepo = ref.watch(projectContractorsRepositoryProvider);
  final photosRepo = ref.watch(projectPhotosRepositoryProvider);

  final results = await Future.wait<Object?>([
    safeLoad<List<ProjectPhase>>(
      () => phasesRepo.listPhases(projectId),
      const <ProjectPhase>[],
    ),
    safeLoad<ProjectBudgetSummary?>(() => budgetRepo.summary(projectId), null),
    safeLoad<List<ProjectContractor>>(
      () => contractorsRepo.listContractors(projectId),
      const <ProjectContractor>[],
    ),
    safeLoad<int?>(() => photosRepo.countPhotos(projectId), null),
    safeLoad<List<PhotoPair>>(
      () => photosRepo.listPairs(projectId),
      const <PhotoPair>[],
    ),
    safeLoad<List<ProjectPhoto>>(
      () => photosRepo.listPhotos(projectId),
      const <ProjectPhoto>[],
    ),
  ]);
  final pairs = results[4]! as List<PhotoPair>;
  final photos = results[5]! as List<ProjectPhoto>;

  return ProjectDoneData(
    project: project,
    phases: results[0]! as List<ProjectPhase>,
    budget: results[1] as ProjectBudgetSummary?,
    contractors: results[2]! as List<ProjectContractor>,
    photoCount: results[3] as int?,
    pair: _pickPair(pairs, photos),
  );
}

/// The first finished pair; else the earliest "before" with the latest
/// "after" photo; else null.
DonePair? _pickPair(List<PhotoPair> pairs, List<ProjectPhoto> photos) {
  final byId = {for (final p in photos) p.id: p};
  for (final pair in pairs) {
    final before = byId[pair.beforePhotoId];
    final after = pair.afterPhotoId == null ? null : byId[pair.afterPhotoId];
    if (before != null && after != null) {
      return DonePair(before: before, after: after, pairId: pair.id);
    }
  }
  final befores = [for (final p in photos) if (p.photoType == 'before') p]
    ..sort((a, b) => a.date.compareTo(b.date));
  final afters = [for (final p in photos) if (p.photoType == 'after') p]
    ..sort((a, b) => b.date.compareTo(a.date));
  if (befores.isEmpty || afters.isEmpty) return null;
  return DonePair(before: befores.first, after: afters.first);
}
