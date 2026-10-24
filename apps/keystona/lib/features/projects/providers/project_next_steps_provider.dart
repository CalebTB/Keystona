import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/project_contractor.dart';
import '../models/project_payment.dart';
import '../models/project_step.dart';
import '../services/project_plan_service.dart';
import '../services/project_status_service.dart';
import 'project_contractors_repository_provider.dart';
import 'project_detail_data_provider.dart' show safeLoad;
import 'project_steps_repository_provider.dart';
import 'projects_provider.dart';

part 'project_next_steps_provider.g.dart';

/// Who to call for a next step.
class CallTarget {
  const CallTarget({required this.name, required this.phone});
  final String name;
  final String phone;
}

/// A next step with the person to call, when one can be found.
class NextStepEntry {
  const NextStepEntry(this.step, {this.call});
  final NextStep step;
  final CallTarget? call;
}

/// How long "Snooze" hides a step.
const int kSnoozeDays = 3;

/// Keys of derived steps snoozed in this session. Derived steps are never
/// stored, so their snooze only lasts while the Projects screens are open.
@riverpod
class SnoozedStepKeys extends _$SnoozedStepKeys {
  @override
  Set<String> build() => const {};

  void add(String key) => state = {...state, key};

  void remove(String key) => state = {...state}..remove(key);
}

/// Open steps across every in-progress project, most urgent first: the steps
/// people made plus the ones derived from phases and payments.
@riverpod
Future<List<NextStepEntry>> projectNextSteps(Ref ref) async {
  final overviews = await ref.watch(projectsProvider.future);
  final snoozed = ref.watch(snoozedStepKeysProvider);
  final stepsRepo = ref.watch(projectStepsRepositoryProvider);
  final contractorsRepo = ref.watch(projectContractorsRepositoryProvider);
  final today = DateTime.now();

  final names = {for (final o in overviews) o.id: o.project.name};
  final stored = await safeLoad<List<ProjectStep>>(
    () => stepsRepo.openStepsForProperty(today: today),
    const <ProjectStep>[],
  );

  final steps = <NextStep>[
    for (final s in stored)
      if (names.containsKey(s.projectId))
        ProjectStatusService.fromStored(
          s,
          projectName: names[s.projectId]!,
          today: today,
        ),
  ];
  final contractorsByProject = <String, List<ProjectContractor>>{};
  for (final o in overviews) {
    if (o.project.status != 'in_progress') continue;
    final contractors = await safeLoad<List<ProjectContractor>>(
      () => contractorsRepo.listContractors(o.id),
      const <ProjectContractor>[],
    );
    final payments = await safeLoad<List<ProjectPayment>>(
      () => contractorsRepo.paymentsForProject(o.id),
      const <ProjectPayment>[],
    );
    contractorsByProject[o.id] = contractors;
    steps.addAll(ProjectStatusService.deriveSteps(
      project: o.project,
      phases: o.phases,
      today: today,
      payments: payments,
      contractorNames: {
        for (final c in contractors) c.id: c.contactCompany ?? c.contactName,
      },
    ));
  }

  return [
    for (final s in ProjectStatusService.rank(steps))
      if (!snoozed.contains(s.key))
        NextStepEntry(s, call: _callTarget(s, contractorsByProject[s.projectId])),
  ];
}

CallTarget? _callTarget(NextStep step, List<ProjectContractor>? contractors) {
  if (contractors == null || contractors.isEmpty) return null;
  ProjectContractor? match;
  if (step.contactId != null) {
    match = contractors.where((c) => c.contactId == step.contactId).firstOrNull;
  }
  if (match == null && step.phaseId != null) {
    match = contractors.where((c) => c.phaseId == step.phaseId).firstOrNull;
  }
  if (match == null && contractors.length == 1) match = contractors.first;
  final phone = match?.contactPhone;
  if (match == null || phone == null || phone.trim().isEmpty) return null;
  return CallTarget(
    name: match.contactCompany ?? match.contactName,
    phone: phone,
  );
}

/// The date a step is hidden until when snoozed today.
DateTime snoozeUntil([DateTime? today]) => ProjectPlanService.addDays(
      today ?? DateTime.now(),
      kSnoozeDays,
    );
