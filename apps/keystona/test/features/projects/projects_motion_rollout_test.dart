import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/widgets/aurora/aurora_reveal.dart';
import 'package:keystona/core/widgets/aurora/aurora_row_transition.dart';
import 'package:keystona/core/widgets/aurora/aurora_swipe_delete.dart';
import 'package:keystona/features/projects/notes_copy.dart';
import 'package:keystona/features/projects/screens/project_contractors_screen.dart';
import 'package:keystona/features/projects/screens/project_documents_screen.dart';
import 'package:keystona/features/projects/screens/project_journal_screen.dart';
import 'package:keystona/features/projects/screens/project_link_docs_screen.dart';
import 'package:keystona/features/projects/widgets/contractor_skeleton.dart';
import 'package:keystona/features/projects/widgets/note_skeleton.dart';
import 'package:keystona/features/projects/widgets/projdoc_skeleton.dart';

import '../../support/fake_projects_repositories.dart';
import 'people_docs/people_docs_harness.dart';

PeopleDocsFakes _fakes() => PeopleDocsFakes(
  notes: FakeProjectNotesRepository(
    notes: [
      noteRow(
        'n3',
        title: 'Grout: going with warm gray',
        content: 'Picked Warm Gray 165 with Mike.',
        kind: 'decided',
        date: DateTime(2026, 10, 4),
      ),
      noteRow(
        'n2',
        title: 'Tile delivered, 2 boxes short',
        content: 'Reordering.',
        kind: 'follow_up',
        date: DateTime(2026, 10, 1),
      ),
      noteRow(
        'n1',
        title: 'Tiler started',
        content: 'Backer board up.',
        date: DateTime(2026, 9, 28),
      ),
    ],
  ),
);

void main() {
  group('C10 skeleton to content', () {
    final screens = <String, (Widget, Type)>{
      'notes': (const ProjectJournalScreen(projectId: pid), NoteSkeleton),
      'documents': (
        const ProjectDocumentsScreen(projectId: pid),
        ProjdocSkeleton,
      ),
      'contractors': (
        const ProjectContractorsScreen(projectId: pid),
        ContractorSkeleton,
      ),
      'link docs': (
        const ProjectLinkDocsScreen(projectId: pid),
        ProjdocSkeleton,
      ),
    };
    for (final e in screens.entries) {
      testWidgets('${e.key}: skeleton first, then content at rest', (t) async {
        final (screen, skeleton) = e.value;
        await pumpLoadingFrame(t, screen, _fakes());
        expect(find.byType(skeleton), findsOneWidget);
        expect(find.byType(AuroraSkeletonSwitcher), findsOneWidget);
        await t.pumpAndSettle();
        expect(find.byType(skeleton), findsNothing);
        // Every revealed block ended fully opaque (at rest).
        for (final item in t.widgetList<AuroraRevealItem>(
          find.byType(AuroraRevealItem),
        )) {
          final opacity = find
              .descendant(
                of: find.byWidget(item),
                matching: find.byType(Opacity),
              )
              .first;
          expect(t.widget<Opacity>(opacity).opacity, 1);
        }
      });
    }
  });

  group('notes', () {
    testWidgets('B9: swipe deletes through the same path; Undo restores', (
      t,
    ) async {
      final fakes = _fakes();
      await openScreen(t, const ProjectJournalScreen(projectId: pid), fakes);
      expect(find.byType(AuroraSwipeToDelete), findsNWidgets(3));
      await t.drag(find.text('Tiler started'), const Offset(-320, 0));
      await t.pumpAndSettle();
      expect(
        fakes.notes.notes.firstWhere((n) => n.id == 'n1').deletedAt,
        isNotNull,
      );
      expect(find.text('Tiler started').hitTestable(), findsNothing);
      await t.tap(
        find.descendant(of: find.byType(SnackBar), matching: find.text('Undo')),
      );
      await t.pumpAndSettle();
      expect(
        fakes.notes.notes.firstWhere((n) => n.id == 'n1').deletedAt,
        isNull,
      );
      expect(find.text('Tiler started').hitTestable(), findsOneWidget);
    });

    testWidgets('B4: a posted note enters and flashes', (t) async {
      await openScreen(t, const ProjectJournalScreen(projectId: pid), _fakes());
      expect(
        find.byWidgetPredicate((w) => w is AuroraRowEnterOnce && w.active),
        findsNothing,
      );
      await t.enterText(find.byType(TextField), 'Ordered the vanity.');
      await t.pump();
      await t.tap(find.text(NotesCopy.post));
      await t.pump();
      await t.pump();
      expect(
        find.byWidgetPredicate((w) => w is AuroraRowEnterOnce && w.active),
        findsOneWidget,
      );
      await t.pumpAndSettle();
    });

    testWidgets('C9: a filter slides the next row into the freed slot', (
      t,
    ) async {
      await openScreen(t, const ProjectJournalScreen(projectId: pid), _fakes());
      final firstTop = t
          .getTopLeft(find.text('Grout: going with warm gray'))
          .dy;
      await t.tap(find.text(NotesCopy.filterFollowUp));
      await t.pumpAndSettle();
      expect(
        t.getTopLeft(find.text('Tile delivered, 2 boxes short')).dy,
        closeTo(firstTop, 0.5),
      );
      expect(
        find.text('Grout: going with warm gray').hitTestable(),
        findsNothing,
      );
    });
  });
}
