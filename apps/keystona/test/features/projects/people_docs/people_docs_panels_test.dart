import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/features/projects/widgets/panels/contractors_panel.dart';
import 'package:keystona/features/projects/widgets/panels/documents_panel.dart';
import 'package:keystona/features/projects/widgets/panels/notes_panel.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../support/fake_projects_repositories.dart';
import 'people_docs_harness.dart';

Widget _panels() => Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            ContractorsPanel(project: sampleProject()),
            NotesPanel(project: sampleProject()),
            DocumentsPanel(project: sampleProject()),
          ],
        ),
      ),
    );

PeopleDocsFakes _fakes() => PeopleDocsFakes(
      contractors: FakeProjectContractorsRepository(contractors: [
        contractorRow('c1', company: "Mike's Tile & Bath", contactId: 'mt'),
        contractorRow('c2'),
      ]),
      notes: FakeProjectNotesRepository(notes: [
        noteRow('n1', title: 'Tile delivered, 2 boxes short'),
      ]),
      documents: FakeProjectDocumentsRepository(links: [
        linkRow('l1', 'd1', 'receipt'),
        linkRow('l2', 'd2', 'permit'),
      ]),
    );

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testPeopleResponsive('project more rows', _panels, wrap: peopleDocsScope(_fakes()));

  testWidgets('each row shows its summary at the left and a chevron at the right',
      (t) async {
    await openScreen(t, _panels(), _fakes());
    expect(find.text("2 · MIKE'S TILE & BATH, J&R PLUMBING"), findsOneWidget);
    expect(find.text('1 · "TILE DELIVERED, 2 BOXES SHORT" · OCT 5'), findsOneWidget);
    expect(find.text('2 · 1 RECEIPT, 1 PERMIT'), findsOneWidget);
    final w = t.getSize(find.byType(Scaffold)).width;
    for (final title in ['Contractors', 'Notes', 'Documents']) {
      expect(t.getTopLeft(find.text(title)).dx, lessThan(w / 3));
    }
    expect(t.getTopLeft(find.text('Contractors')).dy,
        lessThan(t.getTopLeft(find.text('Notes')).dy));
    expect(t.getTopLeft(find.text('Notes')).dy,
        lessThan(t.getTopLeft(find.text('Documents')).dy));
  });

  testWidgets('empty projects say so', (t) async {
    await openScreen(t, _panels(), PeopleDocsFakes());
    expect(find.text('ADD THE PEOPLE ON THIS JOB'), findsOneWidget);
    expect(find.text('NOTHING YET · JOT A NOTE'), findsOneWidget);
    expect(find.text('NOTHING LINKED YET'), findsOneWidget);
  });
}
