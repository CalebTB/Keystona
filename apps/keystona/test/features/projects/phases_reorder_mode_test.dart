import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:keystona/core/widgets/confirm_dialog.dart';
import 'package:keystona/features/projects/phases_copy.dart';
import 'package:keystona/features/projects/screens/phases_screen.dart';

import '../../support/responsive_harness.dart';
import 'phases_test_support.dart';

Future<GoRouter> _pump(
  WidgetTester tester,
  PhasesHarness h, {
  TestViewport? viewport,
  double scale = 1.0,
}) => pumpRouted(
  tester,
  h,
  const PhasesScreen(projectId: kProjectId),
  viewport: viewport,
  textScale: scale,
  extraRoutes: [
    GoRoute(
      path: '/projects/:projectId/phases/:phaseId/edit',
      builder: (_, state) => Text('edit ${state.pathParameters['phaseId']}'),
    ),
  ],
);

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _reorderMode(WidgetTester tester) =>
    _tap(tester, find.text('Reorder'));

void main() {
  group('reorder mode', () {
    testWidgets('normal mode keeps the overview, reorder mode drops it', (
      tester,
    ) async {
      await _pump(tester, PhasesHarness());
      expect(find.text('Phase 3 of 5 · Tile & fixtures'), findsOneWidget);
      expect(find.textContaining('given to phases'), findsOneWidget);
      await _reorderMode(tester);
      expect(find.text('Phase 3 of 5 · Tile & fixtures'), findsNothing);
      expect(find.textContaining('given to phases'), findsNothing);
      expect(find.text('Hold and drag to change the order'), findsOneWidget);
    });

    testWidgets('timeline: range, single day and not scheduled', (
      tester,
    ) async {
      final phases = kPhases()..add(kPhase('open', 'Open ended', 6, budget: 0));
      await _pump(tester, PhasesHarness(phases: phases));
      await _reorderMode(tester);
      expect(find.text('SEP 28 – OCT 23 · 26 DAYS'), findsOneWidget);
      expect(find.text('NOV 6'), findsOneWidget);
      expect(find.text('NOT SCHEDULED YET'), findsOneWidget);
    });

    testWidgets('rows are numbered and renumber after a drop', (tester) async {
      await _pump(tester, PhasesHarness());
      await _reorderMode(tester);
      for (var n = 1; n <= 5; n++) {
        expect(find.text('$n'), findsOneWidget);
      }
      final before = tester.getTopLeft(find.text('Demo & prep')).dy;
      final first = tester.getTopLeft(find.text('Plumbing rough-in')).dy;
      expect(before, lessThan(first));
      final gesture = await tester.startGesture(
        tester.getCenter(find.byIcon(Icons.drag_indicator_rounded).first),
      );
      await gesture.moveBy(const Offset(0, 100));
      await tester.pump();
      await gesture.moveBy(const Offset(0, 80));
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();
      // The first phase moved down: Plumbing now leads and wears number 1.
      final demoY = tester.getTopLeft(find.text('Demo & prep')).dy;
      final plumbY = tester.getTopLeft(find.text('Plumbing rough-in')).dy;
      expect(plumbY, lessThan(demoY));
      final one = tester.getCenter(find.text('1')).dy;
      expect((one - plumbY).abs(), lessThan(40));
      for (var n = 1; n <= 5; n++) {
        expect(find.text('$n'), findsOneWidget);
      }
    });

    testWidgets('the saved chip says "Order saved" only', (tester) async {
      final h = PhasesHarness();
      await _pump(tester, h);
      await _reorderMode(tester);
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
      expect(find.text('Order saved'), findsOneWidget);
      expect(find.textContaining('dates shifted'), findsNothing);
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
    });

    testWidgets('Edit details opens the phase edit flow for that row', (
      tester,
    ) async {
      final router = await _pump(tester, PhasesHarness());
      await _reorderMode(tester);
      await _tap(tester, find.text('Edit details').at(2));
      expect(router.state.uri.path, '/projects/$kProjectId/phases/tile/edit');
    });

    testWidgets(
      'Delete removes the row through the shared flow, Undo restores',
      (tester) async {
        final h = PhasesHarness();
        await _pump(tester, h);
        await _reorderMode(tester);
        await _tap(tester, find.text('Delete').last);
        expect(find.text(PhasesCopy.deleteConfirmTitle), findsOneWidget);
        final before = tester.getRect(find.text('Final walkthrough')).left;
        await tester.tap(
          find.descendant(
            of: find.byType(ConfirmDialog),
            matching: find.text(PhasesCopy.deleteConfirmAction),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 150));
        expect(
          tester.getRect(find.text('Final walkthrough')).left,
          lessThan(before),
          reason: 'the row slides out before it is removed',
        );
        await tester.pumpAndSettle();
        expect(find.text('Deleted “Final walkthrough”'), findsOneWidget);
        expect(
          h.phasesRepo.phases.firstWhere((p) => p.id == 'final').deletedAt,
          isNotNull,
        );
        expect(find.text('Final walkthrough'), findsNothing);
        await _tap(tester, find.text('Undo'));
        expect(find.text('Final walkthrough'), findsOneWidget);
      },
    );
  });

  group('reorder mode positions', () {
    for (final viewport in activeViewports) {
      for (final scale in scalesFor(viewport)) {
        testWidgets(
          'row parts stay inside the row @ ${viewport.name} x$scale',
          (tester) async {
            await _pump(
              tester,
              PhasesHarness(),
              viewport: viewport,
              scale: scale,
            );
            await _reorderMode(tester);
            expect(tester.takeException(), isNull);
            final width = viewport.size.width;
            final handleBox = tester.getRect(
              find.byIcon(Icons.drag_indicator_rounded).first,
            );
            final row = tester.getRect(
              find
                  .ancestor(
                    of: find.text('1'),
                    matching: find.byType(ConstrainedBox),
                  )
                  .first,
            );
            final number = tester.getRect(find.text('1'));
            final name = tester.getRect(find.text('Demo & prep'));
            final edit = tester.getRect(find.text('Edit details').first);
            final delete = tester.getRect(find.text('Delete').first);
            // Handle against the right edge, number against the left.
            expect(row.right - handleBox.right, lessThan(48));
            expect(number.left - row.left, lessThan(48));
            expect(name.left, greaterThan(number.right));
            expect(name.right, lessThanOrEqualTo(handleBox.left + 1));
            // Buttons below the name, inside the screen, Delete after Edit
            // (or wrapped under it).
            expect(edit.top, greaterThan(name.top));
            expect(delete.right, lessThanOrEqualTo(width));
            expect(
              delete.left > edit.right || delete.top >= edit.bottom,
              isTrue,
            );
          },
        );
      }
    }
  });
}
