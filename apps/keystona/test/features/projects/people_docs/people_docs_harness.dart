import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:keystona/features/emergency/providers/emergency_repository_provider.dart';
import 'package:keystona/features/emergency/providers/online_status_provider.dart';
import 'package:keystona/features/projects/models/project.dart';
import 'package:keystona/features/projects/models/project_contractor.dart';
import 'package:keystona/features/projects/models/project_document_link.dart';
import 'package:keystona/features/projects/models/project_journal_note.dart';
import 'package:keystona/features/projects/models/project_payment.dart';
import 'package:keystona/features/projects/models/project_phase.dart';
import 'package:keystona/features/projects/providers/project_budget_repository_provider.dart';
import 'package:keystona/features/projects/providers/project_contractors_repository_provider.dart';
import 'package:keystona/features/projects/providers/project_documents_repository_provider.dart';
import 'package:keystona/features/projects/providers/project_notes_repository_provider.dart';
import 'package:keystona/features/projects/providers/project_phases_repository_provider.dart';
import 'package:keystona/features/projects/providers/project_photos_repository_provider.dart';
import 'package:keystona/features/projects/providers/projects_repository_provider.dart';

import '../../../support/fake_emergency_repository.dart';
import '../../../support/fake_projects_repositories.dart';
import '../../../support/responsive_harness.dart';
import '../../emergency/contacts/contacts_harness.dart';

const pid = 'proj-1';
final today = DateTime(2026, 10, 5);

Project sampleProject() => Project(
      id: pid,
      propertyId: 'property-1',
      userId: 'user-1',
      name: 'Primary bath renovation',
      projectType: 'bathroom_remodel',
      status: 'in_progress',
      createdAt: today,
      updatedAt: today,
    );

ProjectPhase phaseRow(
  String id,
  String name, {
  String status = 'planning',
  int order = 0,
  DateTime? start,
  DateTime? end,
}) =>
    ProjectPhase(
      id: id,
      projectId: pid,
      userId: 'user-1',
      name: name,
      status: status,
      sortOrder: order,
      plannedStartDate: start,
      plannedEndDate: end,
      createdAt: today,
      updatedAt: today,
    );

ProjectContractor contractorRow(
  String id, {
  String contactId = 'jr',
  String name = 'Rob Jenkins',
  String? company = 'J&R Plumbing',
  String? phone = '(256) 555-0186',
  String? email = 'office@jr.co',
  String? role,
  String? phaseId,
  double? contract,
  int? rating,
  String? siteDays,
  String? foundVia,
}) =>
    ProjectContractor(
      id: id,
      projectId: pid,
      contactId: contactId,
      userId: 'user-1',
      contactName: name,
      contactCompany: company,
      contactPhone: phone,
      contactEmail: email,
      role: role,
      phaseId: phaseId,
      contractAmount: contract,
      rating: rating,
      siteDays: siteDays,
      foundVia: foundVia,
      createdAt: today,
    );

ProjectPayment paymentRow(
  String id,
  String contractorId, {
  String label = 'Deposit',
  double amount = 1400,
  DateTime? due,
  DateTime? paid,
}) =>
    ProjectPayment(
      id: id,
      projectId: pid,
      projectContractorId: contractorId,
      userId: 'user-1',
      label: label,
      amount: amount,
      dueOn: due,
      paidOn: paid,
      createdAt: today,
      updatedAt: today,
    );

ProjectDocumentLink linkRow(
  String id,
  String documentId,
  String type, {
  String name = 'Brightway Home',
  DateTime? at,
}) =>
    ProjectDocumentLink(
      id: id,
      projectId: pid,
      documentId: documentId,
      linkType: type,
      linkedBy: 'user-1',
      createdAt: at ?? today,
      documentName: name,
      documentCreatedAt: at ?? today,
    );

ProjectJournalNote noteRow(
  String id, {
  String title = 'Grout: going with warm gray',
  String content = 'Picked Warm Gray 165 with Mike.',
  String kind = 'note',
  bool pinned = false,
  String? contactId,
  String? phaseId,
  DateTime? date,
  DateTime? followUpDone,
}) =>
    ProjectJournalNote(
      id: id,
      projectId: pid,
      userId: 'user-1',
      title: title,
      content: content,
      noteKind: kind,
      isPinned: pinned,
      contactId: contactId,
      phaseId: phaseId,
      followUpDoneAt: followUpDone,
      noteDate: date ?? today,
      createdAt: date ?? today,
      updatedAt: date ?? today,
    );

/// Every fake the contractor, document and note screens read.
class PeopleDocsFakes {
  PeopleDocsFakes({
    FakeProjectContractorsRepository? contractors,
    FakeProjectDocumentsRepository? documents,
    FakeProjectNotesRepository? notes,
    FakeProjectBudgetRepository? budget,
    FakeProjectPhasesRepository? phases,
    FakeProjectPhotosRepository? photos,
    FakeEmergencyRepository? emergency,
  })  : contractors = contractors ?? FakeProjectContractorsRepository(),
        documents = documents ?? FakeProjectDocumentsRepository(),
        notes = notes ?? FakeProjectNotesRepository(),
        budget = budget ?? FakeProjectBudgetRepository(),
        phases = phases ?? FakeProjectPhasesRepository(),
        photos = photos ?? FakeProjectPhotosRepository(),
        emergency =
            emergency ?? FakeEmergencyRepository(contacts: sampleContacts());

  final FakeProjectContractorsRepository contractors;
  final FakeProjectDocumentsRepository documents;
  final FakeProjectNotesRepository notes;
  final FakeProjectBudgetRepository budget;
  final FakeProjectPhasesRepository phases;
  final FakeProjectPhotosRepository photos;
  final FakeEmergencyRepository emergency;
}

Widget Function(Widget) peopleDocsScope(
  PeopleDocsFakes f, {
  bool online = true,
}) =>
    (child) => ProviderScope(
          overrides: [
            projectsRepositoryProvider.overrideWithValue(
              FakeProjectsRepository(projects: [sampleProject()]),
            ),
            projectContractorsRepositoryProvider.overrideWithValue(f.contractors),
            projectDocumentsRepositoryProvider.overrideWithValue(f.documents),
            projectNotesRepositoryProvider.overrideWithValue(f.notes),
            projectBudgetRepositoryProvider.overrideWithValue(f.budget),
            projectPhasesRepositoryProvider.overrideWithValue(f.phases),
            projectPhotosRepositoryProvider.overrideWithValue(f.photos),
            emergencyRepositoryProvider.overrideWithValue(f.emergency),
            onlineStatusProvider.overrideWith(() => FixedOnline(online)),
          ],
          child: child,
        );

/// [testResponsive] that waits for providers to load first (the stock one
/// checks after a single frame, which is still the skeleton).
void testPeopleResponsive(
  String description,
  Widget Function() build, {
  required Widget Function(Widget) wrap,
}) {
  for (final viewport in activeViewports) {
    for (final scale in scalesFor(viewport)) {
      testWidgets('$description @ ${viewport.name}, text x$scale',
          (tester) async {
        await pumpScreen(
          tester,
          build,
          viewport: viewport,
          textScale: scale,
          wrap: wrap,
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  }
}

/// Pumps [screen] at the reference phone and waits for it to load.
Future<void> openScreen(
  WidgetTester tester,
  Widget screen,
  PeopleDocsFakes fakes, {
  bool online = true,
}) async {
  await pumpScreen(
    tester,
    () => screen,
    viewport: kViewports[1],
    wrap: peopleDocsScope(fakes, online: online),
  );
  await tester.pumpAndSettle();
}

/// Like [openScreen], inside a GoRouter (screens that leave use the router).
Future<void> openScreenInRouter(
  WidgetTester tester,
  Widget screen,
  PeopleDocsFakes fakes,
) async {
  tester.view.physicalSize = kViewports[1].size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final router = GoRouter(routes: [
    GoRoute(path: '/', builder: (_, _) => screen),
  ]);
  addTearDown(router.dispose);
  await tester.pumpWidget(
    peopleDocsScope(fakes)(MaterialApp.router(routerConfig: router)),
  );
  await tester.pumpAndSettle();
}

/// Pumps only the first frame of [screen], so its providers are still
/// loading ([pumpScreen] pumps a second frame, after the fakes have answered).
Future<void> pumpLoadingFrame(
  WidgetTester tester,
  Widget screen,
  PeopleDocsFakes fakes,
) async {
  tester.view.physicalSize = kViewports[1].size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    peopleDocsScope(fakes)(MaterialApp(home: screen)),
  );
}
