import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/project.dart';
import '../models/project_budget_item.dart';
import '../models/project_phase.dart';
import 'project_budget_repository_provider.dart';
import 'project_phases_repository_provider.dart';
import 'projects_repository_provider.dart';

part 'phase_context_provider.g.dart';

/// The project the phases belong to (name for the header, type for the
/// suggestions). Null when it no longer exists.
@riverpod
Future<Project?> phaseProject(Ref ref, String projectId) =>
    ref.watch(projectsRepositoryProvider).getProject(projectId);

/// Money facts the phase screens need from the budget (read-only).
class PhaseBudgetFigures {
  const PhaseBudgetFigures({this.total = 0, this.spentByPhase = const {}});

  /// The project budget (what phases can share).
  final double total;

  /// Money spent per phase id (returns subtracted); lines without a phase are
  /// not listed.
  final Map<String, double> spentByPhase;

  double spentFor(String phaseId) => spentByPhase[phaseId] ?? 0;

  static const empty = PhaseBudgetFigures();
}

/// Budget total plus the spend of each phase. A failure leaves the numbers out
/// (the screen then shows what is planned only) instead of failing the screen.
@riverpod
Future<PhaseBudgetFigures> phaseBudget(Ref ref, String projectId) async {
  final repo = ref.watch(projectBudgetRepositoryProvider);
  try {
    final summary = await repo.summary(projectId);
    final items = await repo.items(projectId);
    final spent = <String, double>{};
    for (final item in items) {
      final phaseId = item.phaseId;
      if (phaseId == null) continue;
      spent[phaseId] = (spent[phaseId] ?? 0) + item.amount;
    }
    return PhaseBudgetFigures(total: summary.total, spentByPhase: spent);
  } catch (_) {
    return PhaseBudgetFigures.empty;
  }
}

/// Template phases of a project type (the one-tap suggestions). A failure
/// just means no suggestions.
@riverpod
Future<List<PhaseTemplate>> phaseTemplates(Ref ref, String projectType) async {
  try {
    return await ref
        .watch(projectPhasesRepositoryProvider)
        .loadPhaseTemplates(projectType);
  } catch (_) {
    return const [];
  }
}
