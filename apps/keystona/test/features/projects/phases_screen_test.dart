import 'package:keystona/core/widgets/aurora/aurora_reveal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/widgets/aurora/aurora_arch_refresh.dart';
import 'package:go_router/go_router.dart';
import 'package:keystona/core/widgets/aurora/aurora_pressable.dart';
import 'package:keystona/core/widgets/confirm_dialog.dart';
import 'package:keystona/features/projects/phases_copy.dart';
import 'package:keystona/features/projects/screens/phases_screen.dart';
import 'package:keystona/features/projects/widgets/phase_list_skeleton.dart';

import '../../support/responsive_harness.dart';
import 'phases_test_support.dart';

Widget _screen({VoidCallback? onAllDone}) =>
    PhasesScreen(projectId: kProjectId, onAllDone: onAllDone);

Future<void> _pump(
  WidgetTester tester,
  PhasesHarness h, {
  TestViewport? viewport,
  double scale = 1.0,
  VoidCallback? onAllDone,
}) async {
  await pumpRouted(
    tester,
    h,
    _screen(onAllDone: onAllDone),
    viewport: viewport,
    textScale: scale,
  );
}

/// Scrolls [finder] into view (the list can be taller than the viewport),
/// then taps it.
Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _open(WidgetTester tester, String name) =>
    _tap(tester, find.text(name));

/// Confirms the delete dialog, then lets the row exit and the delete run.
Future<void> _confirmDelete(WidgetTester tester) async {
  expect(find.text(PhasesCopy.deleteConfirmTitle), findsOneWidget);
  await tester.tap(
    find.descendant(
      of: find.byType(ConfirmDialog),
      matching: find.text(PhasesCopy.deleteConfirmAction),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('layout', () {
    for (final viewport in activeViewports) {
      for (final scale in scalesFor(viewport)) {
        testWidgets('loaded and opened @ ${viewport.name}, text x$scale', (
          tester,
        ) async {
          await _pump(
            tester,
            PhasesHarness(),
            viewport: viewport,
            scale: scale,
          );
          expect(tester.takeException(), isNull);
          await _open(tester, 'Tile & fixtures');
          expect(tester.takeException(), isNull);
          await _tap(tester, find.text('Reorder'));
          expect(tester.takeException(), isNull);
        });
      }
    }

    testWidgets('empty state has no overflow at 320 / x2.0', (tester) async {
      await _pump(
        tester,
        PhasesHarness(phases: []),
        viewport: kViewports[0],
        scale: 2.0,
      );
      expect(tester.takeException(), isNull);
      expect(find.text('No phases yet'), findsOneWidget);
    });
  });

  group('positions', () {
    testWidgets('Reorder at the right edge, title and eyebrow at the left', (
      tester,
    ) async {
      await _pump(tester, PhasesHarness());
      final width = kViewports[1].size.width;
      // The pill (not its label) sits against the right screen padding.
      final pill = find.ancestor(
        of: find.text('Reorder'),
        matching: find.byType(AuroraPressable),
      );
      expect(tester.getTopRight(pill).dx, greaterThan(width - 40));
      expect(tester.getTopLeft(find.text('Phases')).dx, lessThan(40));
      expect(
        tester.getTopLeft(find.text('PRIMARY BATH RENOVATION')).dx,
        lessThan(40),
      );
      expect(find.text('Phase 3 of 5 · Tile & fixtures'), findsOneWidget);
      expect(find.text(r'$1,500 UNASSIGNED'), findsOneWidget);
      final chip = tester.getTopRight(find.text(r'$1,500 UNASSIGNED'));
      expect(chip.dx, greaterThan(width - 60));
    });

    testWidgets(
      'open row: status control spans the row, buttons at the bottom',
      (tester) async {
        await _pump(tester, PhasesHarness());
        await _open(tester, 'Tile & fixtures');
        final planned = tester.getCenter(find.text('Planned'));
        final skip = tester.getCenter(find.text('Skip'));
        expect(skip.dx, greaterThan(planned.dx));
        final edit = tester.getCenter(find.text('Edit details'));
        final delete = tester.getCenter(find.text('Delete'));
        expect(delete.dx, greaterThan(edit.dx));
        expect(delete.dy, greaterThan(skip.dy));
      },
    );
  });

  group('states', () {
    testWidgets('pull to refresh is the arch', (t) async {
      await _pump(t, PhasesHarness());
      expect(
        find.byType(AuroraArchRefresh, skipOffstage: false),
        findsOneWidget,
      );
      expect(find.byType(RefreshIndicator), findsNothing);
    });
    testWidgets('loading shows the skeleton', (tester) async {
      final h = PhasesHarness();
      tester.view.physicalSize = kViewports[1].size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: h.overrides,
          child: MaterialApp(home: _screen()),
        ),
      );
      expect(find.byType(PhaseListSkeleton), findsOneWidget);
      // C10: the skeleton hands over to the content through the switcher.
      expect(find.byType(AuroraSkeletonSwitcher), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.byType(PhaseListSkeleton), findsNothing);
    });

    testWidgets('error offers Try again', (tester) async {
      final h = PhasesHarness()..phasesRepo.failWith = Exception('boom');
      await _pump(tester, h);
      expect(find.text('Try again'), findsOneWidget);
      h.phasesRepo.failWith = null;
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(find.text('Demo & prep'), findsOneWidget);
    });

    testWidgets('empty list explains and offers the add field', (tester) async {
      await _pump(tester, PhasesHarness(phases: []));
      expect(find.text('No phases yet'), findsOneWidget);
      expect(find.text('Add a phase'), findsOneWidget);
      expect(find.text('Reorder'), findsNothing);
    });
  });

  group('actions', () {
    testWidgets('Skip crosses the phase out and keeps it in the list', (
      tester,
    ) async {
      final h = PhasesHarness();
      await _pump(tester, h);
      await _open(tester, 'Paint & trim');
      await _tap(tester, find.text('Skip'));
      expect(
        h.phasesRepo.phases.firstWhere((p) => p.id == 'paint').status,
        'cancelled',
      );
      expect(find.text('SKIP'), findsOneWidget);
      expect(find.text('Phase 3 of 4 · Tile & fixtures'), findsOneWidget);
    });

    testWidgets('a second Active phase asks to mark the first one done', (
      tester,
    ) async {
      final h = PhasesHarness();
      await _pump(tester, h);
      await _open(tester, 'Paint & trim');
      await _tap(tester, find.text('Active'));
      expect(
        find.textContaining('is still active. Mark it done?'),
        findsOneWidget,
      );
      await _tap(tester, find.text('Mark it done'));
      expect(
        h.phasesRepo.phases.firstWhere((p) => p.id == 'tile').status,
        'completed',
      );
      expect(
        h.phasesRepo.phases.firstWhere((p) => p.id == 'paint').status,
        'in_progress',
      );
    });

    testWidgets('Keep both active dismisses the question', (tester) async {
      final h = PhasesHarness();
      await _pump(tester, h);
      await _open(tester, 'Paint & trim');
      await _tap(tester, find.text('Active'));
      await _tap(tester, find.text('Keep both active'));
      expect(find.text('Mark it done'), findsNothing);
      expect(
        h.phasesRepo.phases.firstWhere((p) => p.id == 'tile').status,
        'in_progress',
      );
    });

    testWidgets('finishing the last phase calls onAllDone once', (
      tester,
    ) async {
      final phases = [
        for (final p in kPhases())
          p.id == 'final'
              ? p.copyWith(status: 'in_progress')
              : p.copyWith(status: 'completed'),
      ];
      var calls = 0;
      await _pump(
        tester,
        PhasesHarness(phases: phases),
        onAllDone: () => calls++,
      );
      await _open(tester, 'Final walkthrough');
      await _tap(tester, find.text('Done').last);
      expect(calls, 1);
    });

    testWidgets('delete removes the phase and Undo brings it back', (
      tester,
    ) async {
      final h = PhasesHarness();
      await _pump(tester, h);
      await _open(tester, 'Final walkthrough');
      await _tap(tester, find.text('Delete'));
      await _confirmDelete(tester);
      expect(find.text('Deleted “Final walkthrough”'), findsOneWidget);
      expect(find.text('ITS BUDGET ITEMS STAY ON THE PROJECT'), findsOneWidget);
      expect(
        h.phasesRepo.phases.firstWhere((p) => p.id == 'final').deletedAt,
        isNotNull,
      );
      expect(find.text('Final walkthrough'), findsNothing);
      await _tap(tester, find.text('Undo'));
      expect(
        h.phasesRepo.phases.firstWhere((p) => p.id == 'final').deletedAt,
        isNull,
      );
      expect(find.text('Final walkthrough'), findsOneWidget);
    });

    testWidgets('Delete asks first; Cancel keeps the phase', (tester) async {
      final h = PhasesHarness();
      await _pump(tester, h);
      await _open(tester, 'Final walkthrough');
      await _tap(tester, find.text('Delete'));
      expect(find.text(PhasesCopy.deleteConfirmTitle), findsOneWidget);
      expect(
        h.phasesRepo.phases.firstWhere((p) => p.id == 'final').deletedAt,
        isNull,
      );
      await tester.tap(find.text(PhasesCopy.cancel).last);
      await tester.pumpAndSettle();
      expect(find.text('Final walkthrough'), findsOneWidget);
      expect(
        h.phasesRepo.phases.firstWhere((p) => p.id == 'final').deletedAt,
        isNull,
      );
    });

    testWidgets('a confirmed delete collapses the row before removing it', (
      tester,
    ) async {
      final h = PhasesHarness();
      await _pump(tester, h);
      await _open(tester, 'Final walkthrough');
      await _tap(tester, find.text('Delete'));
      final before = tester.getRect(find.text('Final walkthrough')).left;
      await tester.tap(
        find.descendant(
          of: find.byType(ConfirmDialog),
          matching: find.text(PhasesCopy.deleteConfirmAction),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      // Mid-exit: the row is still there (sliding left), not deleted yet.
      expect(find.text('Final walkthrough'), findsOneWidget);
      expect(
        tester.getRect(find.text('Final walkthrough')).left,
        lessThan(before),
      );
      expect(
        h.phasesRepo.phases.firstWhere((p) => p.id == 'final').deletedAt,
        isNull,
      );
      await tester.pumpAndSettle();
      expect(find.text('Final walkthrough'), findsNothing);
      expect(
        h.phasesRepo.phases.firstWhere((p) => p.id == 'final').deletedAt,
        isNotNull,
      );
    });

    testWidgets('adding a phase appends it and opens it', (tester) async {
      final h = PhasesHarness();
      await _pump(tester, h);
      await tester.enterText(find.byType(TextField), 'Permit inspection');
      await tester.pump();
      await _tap(tester, find.text('Add'));
      final added = h.phasesRepo.phases.last;
      expect(added.name, 'Permit inspection');
      expect(added.status, 'planning');
      expect(added.sortOrder, 6);
      expect(find.text('Edit details'), findsOneWidget);
    });

    testWidgets('reorder moves a phase and keeps its dates', (tester) async {
      final h = PhasesHarness();
      await _pump(tester, h);
      await _tap(tester, find.text('Reorder'));
      expect(find.text('Hold and drag to change the order'), findsOneWidget);
      final gesture = await tester.startGesture(
        tester.getCenter(find.byIcon(Icons.drag_indicator_rounded).first),
      );
      await gesture.moveBy(const Offset(0, 100));
      await tester.pump();
      await gesture.moveBy(const Offset(0, 80));
      await tester.pump();
      await gesture.up();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      // D7: the lime "Order saved" chip shows after the save, then goes.
      expect(find.text('Order saved'), findsOneWidget);
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
      expect(find.text('Order saved'), findsNothing);
      final order = [...h.phasesRepo.phases]
        ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
      expect(order.first.id, 'plumb');
      expect(order[1].id, 'demo');
      expect(order[1].plannedStartDate, DateTime(2026, 8, 31));
      expect(find.text('Done'), findsOneWidget);
    });

    testWidgets('offline: a status change says so and changes nothing', (
      tester,
    ) async {
      final h = PhasesHarness(online: false);
      await _pump(tester, h);
      await _open(tester, 'Paint & trim');
      await _tap(tester, find.text('Skip'));
      expect(
        find.text('Phases can be changed when you are back online.'),
        findsOneWidget,
      );
      expect(
        h.phasesRepo.phases.firstWhere((p) => p.id == 'paint').status,
        'planning',
      );
    });

    testWidgets('Edit details opens PhaseEdit for that phase', (tester) async {
      final router = await pumpRouted(
        tester,
        PhasesHarness(),
        _screen(),
        extraRoutes: [
          GoRoute(
            path: '/projects/:projectId/phases/:phaseId/edit',
            builder: (_, state) =>
                Text('edit ${state.pathParameters['phaseId']}'),
          ),
        ],
      );
      await _open(tester, 'Tile & fixtures');
      await _tap(tester, find.text('Edit details'));
      expect(router.state.uri.path, '/projects/$kProjectId/phases/tile/edit');
    });
  });
}
