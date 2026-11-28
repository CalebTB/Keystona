import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/widgets/aurora/aurora_button.dart';
import 'package:keystona/core/widgets/aurora/aurora_chip.dart';
import 'package:keystona/core/widgets/aurora/aurora_glide_group.dart';
import 'package:keystona/core/widgets/aurora/aurora_shake.dart';
import 'package:keystona/features/projects/notes_copy.dart';
import 'package:keystona/features/projects/presenters/note_presenter.dart';
import 'package:keystona/features/projects/screens/project_journal_screen.dart';
import 'package:keystona/features/projects/widgets/note_skeleton.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../support/fake_projects_repositories.dart';
import 'people_docs_harness.dart';

PeopleDocsFakes _fakes({bool empty = false}) {
  return PeopleDocsFakes(
    notes: FakeProjectNotesRepository(
      notes: empty
          ? []
          : [
              noteRow(
                'n3',
                title: 'Grout: going with warm gray',
                content: 'Picked Warm Gray 165 with Mike.',
                kind: 'decided',
                pinned: true,
                phaseId: 'ph3',
                contactId: 'mt',
                date: DateTime(2026, 10, 4),
              ),
              noteRow(
                'n2',
                title: 'Tile delivered, 2 boxes short',
                content: 'Stone & Tile Co. is reordering.',
                kind: 'follow_up',
                phaseId: 'ph3',
                date: DateTime(2026, 10, 1),
              ),
              noteRow(
                'n1',
                title: 'Tiler started',
                content: 'Backer board up on the shower walls.',
                date: DateTime(2026, 9, 28),
              ),
            ],
    ),
    phases: FakeProjectPhasesRepository(
      phases: [
        phaseRow('ph3', 'Tile & fixtures', status: 'in_progress', order: 1),
      ],
    ),
  );
}

Future<void> _tapVisible(WidgetTester t, Finder f) async {
  await t.ensureVisible(f);
  await t.pumpAndSettle();
  await t.tap(f);
  await t.pumpAndSettle();
}

/// Horizontal offset of the first [AuroraShake] (non-zero mid-shake, A6).
double _shakeDx(WidgetTester t) => t
    .widget<Transform>(
      find
          .descendant(
            of: find.byType(AuroraShake).first,
            matching: find.byType(Transform),
          )
          .first,
    )
    .transform
    .getTranslation()
    .x;

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testPeopleResponsive(
    'project notes',
    () => const ProjectJournalScreen(projectId: pid),
    wrap: peopleDocsScope(_fakes()),
  );

  testWidgets('counts, pinned first, kind words', (t) async {
    await openScreen(t, const ProjectJournalScreen(projectId: pid), _fakes());
    expect(find.text('3 NOTES · 1 DECISION · 1 TO FOLLOW UP'), findsOneWidget);
    final pinned = t.getTopLeft(find.text('Grout: going with warm gray')).dy;
    final newer = t.getTopLeft(find.text('Tile delivered, 2 boxes short')).dy;
    final oldest = t.getTopLeft(find.text('Tiler started')).dy;
    expect(pinned, lessThan(newer));
    expect(newer, lessThan(oldest));
    expect(find.text('DECIDED'), findsOneWidget);
    expect(find.text('FOLLOW UP'), findsOneWidget);
    expect(find.text('· ${NotesCopy.pinned}'), findsOneWidget);
    expect(find.text('TILE & FIXTURES'), findsNWidgets(3));
  });

  testWidgets('positions: Post at the right edge, camera at the left', (
    t,
  ) async {
    await openScreen(t, const ProjectJournalScreen(projectId: pid), _fakes());
    final w = t.getSize(find.byType(ProjectJournalScreen)).width;
    expect(t.getRect(find.byType(SaveButton)).right, greaterThan(w - 40));
    expect(
      t.getTopLeft(find.byIcon(Icons.photo_camera_outlined)).dx,
      lessThan(w / 4),
    );
  });

  testWidgets('the filter pill glides to the tapped option (C13)', (t) async {
    await openScreen(t, const ProjectJournalScreen(projectId: pid), _fakes());
    final group = find.byType(AuroraGlideGroup<NoteFilter>);
    final from = t.getCenter(find.text(NotesCopy.filterAll)).dx;
    final to = t.getCenter(find.text(NotesCopy.filterDecisions)).dx;

    await t.tap(find.text(NotesCopy.filterDecisions));
    await t.pump();
    await t.pump(const Duration(milliseconds: 100));
    final mid = debugGlidePills(t.renderObject(group));
    expect(mid, hasLength(1));
    final x = t.getTopLeft(group).dx + mid.single.center.dx;
    expect(x, greaterThan(from));
    expect(x, lessThan(to));

    await t.pumpAndSettle();
    final end = debugGlidePills(t.renderObject(group));
    expect(t.getTopLeft(group).dx + end.single.center.dx, closeTo(to, 1));
  });

  testWidgets('filters narrow the list', (t) async {
    await openScreen(t, const ProjectJournalScreen(projectId: pid), _fakes());
    expect(find.byType(FilterPillFace), findsNWidgets(4));
    await t.tap(find.text(NotesCopy.filterDecisions));
    await t.pumpAndSettle();
    // C9: rows that do not match stay built but hidden (no taps, no space).
    expect(
      find.text('Grout: going with warm gray').hitTestable(),
      findsOneWidget,
    );
    expect(find.text('Tiler started').hitTestable(), findsNothing);
    await t.tap(find.text(NotesCopy.filterFollowUp));
    await t.pumpAndSettle();
    expect(
      find.text('Tile delivered, 2 boxes short').hitTestable(),
      findsOneWidget,
    );
    expect(
      find.text('Grout: going with warm gray').hitTestable(),
      findsNothing,
    );
  });

  testWidgets('a filter with no notes fades its empty line in (C9)', (t) async {
    await openScreen(t, const ProjectJournalScreen(projectId: pid), _fakes());
    final line = find.text(NotesCopy.filterEmptyPhotos);
    expect(line, findsNothing);
    await t.tap(find.text(NotesCopy.filterPhotos));
    await t.pump();
    await t.pump(const Duration(milliseconds: 50));
    // The rows are still fading out: the line must not be on screen yet.
    double opacity() => t
        .widget<Opacity>(
          find.ancestor(of: line, matching: find.byType(Opacity)).first,
        )
        .opacity;
    if (line.evaluate().isNotEmpty) expect(opacity(), lessThan(0.5));
    final filters = t.getRect(find.byType(FilterPillFace).first);
    await t.pumpAndSettle();
    expect(opacity(), 1);
    // Position: the line sits below the filter chips, at the left edge.
    final rect = t.getRect(line);
    expect(rect.top, greaterThan(filters.bottom));
    expect(
      rect.left,
      lessThan(t.getSize(find.byType(ProjectJournalScreen)).width / 4),
    );
    // Back to All: the line goes away.
    await t.tap(find.text(NotesCopy.filterAll));
    await t.pumpAndSettle();
    expect(line, findsNothing);
  });

  testWidgets(
    'Post stays disabled until typed; kind cycles; first sentence is the title',
    (t) async {
      final fakes = _fakes(empty: true);
      await openScreen(t, const ProjectJournalScreen(projectId: pid), fakes);
      await t.tap(find.text(NotesCopy.post), warnIfMissed: false);
      await t.pumpAndSettle();
      expect(fakes.notes.notes, isEmpty);
      await t.tap(find.text('NOTE'));
      await t.pumpAndSettle();
      expect(find.text('DECIDED'), findsOneWidget);
      await t.enterText(
        find.byType(TextField),
        'Going with warm gray. Mike needs it by Wednesday.',
      );
      await t.pumpAndSettle();
      await t.tap(find.text(NotesCopy.post));
      await t.pumpAndSettle();
      final saved = fakes.notes.notes.single;
      expect(saved.noteKind, 'decided');
      expect(saved.title, 'Going with warm gray');
      expect(saved.content, 'Mike needs it by Wednesday.');
      expect(find.text('Going with warm gray'), findsOneWidget);
    },
  );

  testWidgets('Post with nothing typed shakes the composer and posts nothing', (
    t,
  ) async {
    final fakes = _fakes();
    await openScreen(t, const ProjectJournalScreen(projectId: pid), fakes);
    final before = fakes.notes.notes.length;
    await t.tap(find.text(NotesCopy.post));
    await t.pump();
    await t.pump(const Duration(milliseconds: 50));
    expect(_shakeDx(t), isNot(0));
    await t.pumpAndSettle();
    expect(find.text(NotesCopy.addNote.toUpperCase()), findsOneWidget);
    expect(fakes.notes.notes.length, before);
  });

  testWidgets('open a card to pin it', (t) async {
    final fakes = _fakes();
    await openScreen(t, const ProjectJournalScreen(projectId: pid), fakes);
    await _tapVisible(t, find.text('Tiler started'));
    await _tapVisible(t, find.text(NotesCopy.pin));
    expect(fakes.notes.notes.firstWhere((n) => n.id == 'n1').isPinned, isTrue);
  });

  testWidgets('a follow-up can be marked done and reopened', (t) async {
    final fakes = _fakes();
    await openScreen(t, const ProjectJournalScreen(projectId: pid), fakes);
    await _tapVisible(t, find.text('Tile delivered, 2 boxes short'));
    await _tapVisible(t, find.text(NotesCopy.markDone));
    expect(
      fakes.notes.notes.firstWhere((n) => n.id == 'n2').followUpDoneAt,
      isNotNull,
    );
    expect(find.text(NotesCopy.followUpDone), findsOneWidget);
    await _tapVisible(t, find.text(NotesCopy.reopen));
    expect(
      fakes.notes.notes.firstWhere((n) => n.id == 'n2').followUpDoneAt,
      isNull,
    );
  });

  testWidgets('deleting a note can be undone', (t) async {
    final fakes = _fakes();
    await openScreen(t, const ProjectJournalScreen(projectId: pid), fakes);
    await _tapVisible(t, find.text('Tiler started'));
    await _tapVisible(t, find.text(NotesCopy.edit));
    await _tapVisible(t, find.text(NotesCopy.delete));
    expect(
      fakes.notes.notes.firstWhere((n) => n.id == 'n1').deletedAt,
      isNotNull,
    );
    await t.tap(
      find.descendant(of: find.byType(SnackBar), matching: find.text('Undo')),
    );
    await t.pumpAndSettle();
    expect(fakes.notes.notes.firstWhere((n) => n.id == 'n1').deletedAt, isNull);
    expect(find.text('Tiler started'), findsOneWidget);
  });

  testWidgets('offline: pinning is refused', (t) async {
    final fakes = _fakes();
    await openScreen(
      t,
      const ProjectJournalScreen(projectId: pid),
      fakes,
      online: false,
    );
    await _tapVisible(t, find.text('Tiler started'));
    await _tapVisible(t, find.text(NotesCopy.pin));
    expect(find.text(NotesCopy.needsConnection), findsOneWidget);
    expect(fakes.notes.notes.firstWhere((n) => n.id == 'n1').isPinned, isFalse);
  });

  testWidgets('empty state', (t) async {
    await openScreen(
      t,
      const ProjectJournalScreen(projectId: pid),
      _fakes(empty: true),
    );
    expect(find.text(NotesCopy.emptyTitle), findsOneWidget);
  });

  testWidgets('error shows the retry view', (t) async {
    final fakes = _fakes()..notes.failWith = Exception('boom');
    await openScreen(t, const ProjectJournalScreen(projectId: pid), fakes);
    expect(find.text(NotesCopy.loadError), findsOneWidget);
  });

  testWidgets('loading shows the skeleton', (t) async {
    await pumpLoadingFrame(
      t,
      const ProjectJournalScreen(projectId: pid),
      _fakes(),
    );
    expect(find.byType(NoteSkeleton), findsOneWidget);
    await t.pumpAndSettle();
  });
}
