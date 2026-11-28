import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/features/emergency/models/emergency_hub_overview.dart';
import 'package:keystona/features/emergency/models/insurance_policy.dart';
import 'package:keystona/features/emergency/providers/emergency_hub_provider.dart';
import 'package:keystona/features/emergency/providers/emergency_repository_provider.dart';
import 'package:keystona/features/emergency/providers/insurance_provider.dart';
import 'package:keystona/features/projects/models/project_contractor.dart';
import 'package:keystona/features/projects/models/project_payment.dart';
import 'package:keystona/features/projects/providers/project_actions_provider.dart';
import 'package:keystona/features/projects/providers/project_contractors_provider.dart';
import 'package:keystona/features/projects/providers/project_contractors_repository_provider.dart';
import 'package:keystona/features/projects/providers/projects_provider.dart';
import 'package:keystona/features/projects/providers/projects_repository_provider.dart';

import '../features/projects/people_docs/people_docs_harness.dart';
import '../features/projects/projects_shell_harness.dart';
import '../support/fake_emergency_repository.dart';
import '../support/fake_projects_repositories.dart';

/// Riverpod 3.4 throws `UnmountedRefException` when a disposed provider's ref
/// or state is used. A write that finishes after its screen left must still
/// succeed and still refresh the sibling providers that are alive.

class _GatedEmergencyRepo extends FakeEmergencyRepository {
  _GatedEmergencyRepo() : super();
  final gate = Completer<void>();
  int hubFetches = 0;

  @override
  Future<InsurancePolicy> addInsurance(Map<String, dynamic> data) async {
    await gate.future;
    return super.addInsurance(data);
  }

  @override
  Future<EmergencyHubOverview> fetchHub() {
    hubFetches++;
    return super.fetchHub();
  }
}

class _GatedContractorsRepo extends FakeProjectContractorsRepository {
  final gate = Completer<void>();

  @override
  Future<ProjectContractor> restoreContractor(
    ProjectContractor removed,
    List<ProjectPayment> restoredPayments,
  ) async {
    await gate.future;
    return super.restoreContractor(removed, restoredPayments);
  }
}

void main() {
  test('notifier write finishing after dispose succeeds and still refreshes '
      'the hub (insurance addPolicy)', () async {
    final repo = _GatedEmergencyRepo();
    final container = ProviderContainer(
      overrides: [emergencyRepositoryProvider.overrideWithValue(repo)],
    );
    addTearDown(container.dispose);
    final hub = container.listen(emergencyHubProvider, (_, _) {});
    final sub = container.listen(insurancePoliciesProvider, (_, _) {});
    await container.read(insurancePoliciesProvider.future);
    await container.read(emergencyHubProvider.future);
    final fetchesBefore = repo.hubFetches;

    final notifier = container.read(insurancePoliciesProvider.notifier);
    final write = notifier.addPolicy({
      'policy_type': 'homeowners',
      'carrier': 'Statewide Mutual',
    });
    sub.close(); // the form closed: autoDispose drops the notifier
    await container.pump();
    repo.gate.complete();

    final saved = await write; // must not throw UnmountedRefException
    expect(saved.carrier, 'Statewide Mutual');
    await container.read(emergencyHubProvider.future);
    expect(repo.hubFetches, greaterThan(fetchesBefore));
    hub.close();
  });

  test('notifier Undo finishing after dispose does not fail '
      '(contractors restore)', () async {
    final repo = _GatedContractorsRepo();
    final removed = RemovedContractor(contractorRow('pc1'), const []);
    final container = ProviderContainer(
      overrides: [projectContractorsRepositoryProvider.overrideWithValue(repo)],
    );
    addTearDown(container.dispose);
    final provider = projectContractorsProvider(pid);
    final sub = container.listen(provider, (_, _) {});
    await container.read(provider.future);

    final restore = container.read(provider.notifier).restore(removed);
    sub.close();
    await container.pump();
    repo.gate.complete();

    await restore; // must not throw
    expect(repo.contractors.map((c) => c.id), ['pc1']);
  });

  test('actions provider read only (no watcher) still refreshes the lists '
      'after the write', () async {
    final repos = ProjectsTestRepos()..seed(project('bath'));
    final container = ProviderContainer(
      overrides: [projectsRepositoryProvider.overrideWithValue(repos.projects)],
    );
    addTearDown(container.dispose);
    final list = container.listen(projectsProvider, (_, _) {});
    expect(
      (await container.read(projectsProvider.future)).single.project.name,
      'Primary bath renovation',
    );

    // A screen that only `ref.read`s the actions: the autoDispose provider is
    // gone before the write returns.
    final actions = container.read(projectActionsProvider);
    await container.pump();
    final saved = await actions.update('bath', {'name': 'Hall bath'});

    expect(saved.name, 'Hall bath');
    expect(
      (await container.read(projectsProvider.future)).single.project.name,
      'Hall bath',
    );
    list.close();
  });
}
