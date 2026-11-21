import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/widgets/aurora/aurora_shake.dart';
import 'package:keystona/features/projects/models/project_phase.dart';
import 'package:keystona/features/projects/phases_copy.dart';
import 'package:keystona/features/projects/phase_form_controller.dart';
import 'package:keystona/features/projects/screens/phase_form_screen.dart';

import '../../support/responsive_harness.dart';
import 'phases_test_support.dart';

Widget _edit(ProjectPhase phase, {VoidCallback? onAllDone}) => PhaseFormScreen(
  projectId: kProjectId,
  existingPhase: phase,
  onAllDone: onAllDone,
);

ProjectPhase _tile() => kPhases()[2];

Future<void> _pump(
  WidgetTester tester,
  PhasesHarness h,
  Widget screen, {
  TestViewport? viewport,
  double scale = 1.0,
}) => pumpRouted(tester, h, screen, viewport: viewport, textScale: scale);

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
  group('layout', () {
    for (final viewport in activeViewports) {
      for (final scale in scalesFor(viewport)) {
        testWidgets('edit and create @ ${viewport.name}, text x$scale', (
          tester,
        ) async {
          await _pump(
            tester,
            PhasesHarness(),
            _edit(_tile()),
            viewport: viewport,
            scale: scale,
          );
          expect(tester.takeException(), isNull);
          expect(find.text('Edit phase.'), findsOneWidget);
          await _pump(
            tester,
            PhasesHarness(),
            const PhaseFormScreen(projectId: kProjectId),
            viewport: viewport,
            scale: scale,
          );
          expect(tester.takeException(), isNull);
          expect(find.text('New phase.'), findsOneWidget);
        });
      }
    }
  });

  group('positions', () {
    testWidgets('Cancel at the left edge, Save phase at the right edge', (
      tester,
    ) async {
      await _pump(tester, PhasesHarness(), _edit(_tile()));
      final width = kViewports[1].size.width;
      expect(tester.getTopLeft(find.text('Cancel')).dx, lessThan(40));
      expect(
        tester.getTopRight(find.text('Save phase')).dx,
        greaterThan(width - 40),
      );
      final title = tester.getCenter(find.text('Edit phase.')).dx;
      expect(title, closeTo(width / 2, 40));
    });

    testWidgets('Starts left of Ends; Delete is centered under the form', (
      tester,
    ) async {
      await _pump(tester, PhasesHarness(), _edit(_tile()));
      final starts = tester.getCenter(find.text('STARTS'));
      final ends = tester.getCenter(find.text('ENDS'));
      expect(ends.dx, greaterThan(starts.dx));
      final delete = tester.getCenter(find.text('Delete this phase'));
      expect(delete.dx, closeTo(kViewports[1].size.width / 2, 20));
    });

    testWidgets('large text stacks the dates', (tester) async {
      await _pump(tester, PhasesHarness(), _edit(_tile()), scale: 1.5);
      final starts = tester.getCenter(find.text('STARTS'));
      final ends = tester.getCenter(find.text('ENDS'));
      expect(ends.dy, greaterThan(starts.dy));
    });
  });

  group('content', () {
    testWidgets('shows the phase, its schedule help and its money', (
      tester,
    ) async {
      await _pump(tester, PhasesHarness(), _edit(_tile()));
      expect(find.text('Tile & fixtures'), findsOneWidget);
      expect(find.text('6,000'), findsOneWidget);
      expect(find.text('26 DAYS · PAINT & TRIM STARTS OCT 26'), findsOneWidget);
      expect(find.text(r'$4,580 spent'), findsOneWidget);
      expect(
        find.text(r'$1,420 LEFT IN THIS PHASE · 76% USED'),
        findsOneWidget,
      );
      expect(
        find.text('PLANNED IS OFF — WORK ON THIS PHASE HAS STARTED'),
        findsOneWidget,
      );
      expect(
        find.text('BUDGET ITEMS AND NOTES STAY ON THE PROJECT'),
        findsOneWidget,
      );
    });

    testWidgets('Planned is dashed and does nothing once work has started', (
      tester,
    ) async {
      await _pump(tester, PhasesHarness(), _edit(_tile()));
      await tester.tap(find.text('Planned'));
      await tester.pump();
      expect(
        find.text('MARKS IT FINISHED · PAINT & TRIM BECOMES THE NEXT PHASE'),
        findsNothing,
      );
      await tester.tap(find.text('Done'));
      await tester.pump();
      expect(
        find.text('MARKS IT FINISHED · PAINT & TRIM BECOMES THE NEXT PHASE'),
        findsOneWidget,
      );
      await tester.tap(find.text('Skip'));
      await tester.pump();
      expect(
        find.text('STAYS IN THE LIST, CROSSED OUT · LEAVES THE PROGRESS BAR'),
        findsOneWidget,
      );
    });

    testWidgets('over budget says how much and how to fix it', (tester) async {
      await _pump(tester, PhasesHarness(), _edit(_tile()));
      await tester.enterText(find.byType(TextField).last, '4000');
      await tester.pump();
      expect(
        find.text(r'$580 OVER — RAISE IT OR MOVE MONEY FROM CONTINGENCY'),
        findsOneWidget,
      );
    });

    testWidgets('create mode has no Delete and no spent bar', (tester) async {
      await _pump(
        tester,
        PhasesHarness(),
        const PhaseFormScreen(projectId: kProjectId),
      );
      expect(find.text('Delete this phase'), findsNothing);
      expect(find.textContaining('spent'), findsNothing);
    });
  });

  group('saving', () {
    testWidgets('an empty name shakes the field and saves nothing', (
      tester,
    ) async {
      final h = PhasesHarness();
      await _pump(tester, h, _edit(_tile()));
      await tester.enterText(find.byType(TextField).first, '  ');
      await tester.pump();
      await tester.tap(find.text('Save phase'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(_shakeDx(tester), isNot(0));
      await tester.pumpAndSettle();
      expect(find.text(PhasesCopy.nameRequired.toUpperCase()), findsOneWidget);
      expect(find.text('Edit phase.'), findsOneWidget);
      expect(
        h.phasesRepo.phases.firstWhere((p) => p.id == 'tile').name,
        'Tile & fixtures',
      );
    });

    testWidgets('Save writes the fields and closes the sheet', (tester) async {
      final h = PhasesHarness();
      await _pump(tester, h, _edit(_tile()));
      await tester.enterText(find.byType(TextField).first, 'Tile and fixtures');
      await tester.enterText(find.byType(TextField).last, '6500');
      await tester.pump();
      await tester.tap(find.text('Save phase'));
      await tester.pumpAndSettle();
      final saved = h.phasesRepo.phases.firstWhere((p) => p.id == 'tile');
      expect(saved.name, 'Tile and fixtures');
      expect(saved.plannedBudget, 6500);
      expect(saved.plannedStartDate, DateTime(2026, 9, 28));
      expect(find.text('home'), findsOneWidget);
    });

    testWidgets(
      'status Done through Save, and onAllDone when it was the last',
      (tester) async {
        final phases = [
          for (final p in kPhases())
            p.id == 'final'
                ? p.copyWith(status: 'in_progress')
                : p.copyWith(status: 'completed'),
        ];
        var calls = 0;
        final h = PhasesHarness(phases: phases);
        await _pump(
          tester,
          h,
          _edit(
            phases.last.copyWith(status: 'in_progress'),
            onAllDone: () => calls++,
          ),
        );
        await tester.tap(find.text('Done'));
        await tester.pump();
        await tester.tap(find.text('Save phase'));
        await tester.pumpAndSettle();
        expect(
          h.phasesRepo.phases.firstWhere((p) => p.id == 'final').status,
          'completed',
        );
        expect(calls, 1);
      },
    );

    testWidgets('create adds a phase with its details', (tester) async {
      final h = PhasesHarness();
      await _pump(tester, h, const PhaseFormScreen(projectId: kProjectId));
      await tester.enterText(find.byType(TextField).first, 'Electrical');
      await tester.pump();
      await tester.tap(find.text('Save phase'));
      await tester.pumpAndSettle();
      expect(h.phasesRepo.phases.last.name, 'Electrical');
      expect(find.text('home'), findsOneWidget);
    });

    testWidgets('offline: Save says so and writes nothing', (tester) async {
      final h = PhasesHarness(online: false);
      await _pump(tester, h, _edit(_tile()));
      await tester.enterText(find.byType(TextField).first, 'Other name');
      await tester.pump();
      await tester.tap(find.text('Save phase'));
      await tester.pumpAndSettle();
      expect(
        find.text('Phases can be changed when you are back online.'),
        findsOneWidget,
      );
      expect(
        h.phasesRepo.phases.firstWhere((p) => p.id == 'tile').name,
        'Tile & fixtures',
      );
    });

    testWidgets('a failed save says so and stays open', (tester) async {
      final h = PhasesHarness();
      await _pump(tester, h, _edit(_tile()));
      h.phasesRepo.failWith = Exception('boom');
      await tester.enterText(find.byType(TextField).first, 'Other name');
      await tester.pump();
      await tester.tap(find.text('Save phase'));
      await tester.pumpAndSettle();
      expect(find.text('Could not save the phase. Try again.'), findsOneWidget);
      expect(find.text('Edit phase.'), findsOneWidget);
    });
  });

  group('delete', () {
    testWidgets('Delete this phase closes the sheet and offers Undo', (
      tester,
    ) async {
      final h = PhasesHarness();
      await _pump(tester, h, _edit(_tile()));
      await tester.ensureVisible(find.text('Delete this phase'));
      await tester.tap(find.text('Delete this phase'));
      await tester.pumpAndSettle();
      expect(
        h.phasesRepo.phases.firstWhere((p) => p.id == 'tile').deletedAt,
        isNotNull,
      );
      expect(find.text('home'), findsOneWidget);
      expect(find.text('Deleted “Tile & fixtures”'), findsOneWidget);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(
        h.phasesRepo.phases.firstWhere((p) => p.id == 'tile').deletedAt,
        isNull,
      );
    });
  });

  group('PhaseFormController', () {
    test('ends before start blocks saving', () {
      final c = PhaseFormController(existing: _tile());
      expect(c.canSave, isTrue);
      c.setEnd(DateTime(2026, 9, 1));
      expect(c.endsBeforeStart, isTrue);
      expect(c.canSave, isFalse);
      c.dispose();
    });

    test('parses and formats the budget', () {
      final c = PhaseFormController(existing: _tile());
      expect(c.budget.text, '6,000');
      expect(c.budgetAmount, 6000);
      c.budget.text = '';
      expect(c.budgetAmount, isNull);
      c.dispose();
    });
  });
}
