import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/features/projects/models/project_phase.dart';
import 'package:keystona/features/projects/phases_rules.dart';
import 'package:keystona/features/projects/widgets/phase_card.dart';

import '../support/responsive_harness.dart';
import 'projects/phases_test_support.dart';

/// PhaseCard is the expandable row of PhasesEditor. These tests cover overflow
/// on every viewport and WHERE things sit: number and name on the left, the
/// chevron on the right, Delete to the right of Edit details.
Widget _card(
  ProjectPhase phase, {
  String? number = '03',
  bool open = false,
  VoidCallback? onToggle,
  ValueChanged<String>? onStatus,
  VoidCallback? onDelete,
}) =>
    Scaffold(
      body: SingleChildScrollView(
        child: PhaseCard(
          phase: phase,
          numberLabel: number,
          money: PhasesRules.phaseMoney(phase, 4580),
          open: open,
          onToggle: onToggle ?? () {},
          onStatus: onStatus ?? (_) {},
          onEdit: () {},
          onDelete: onDelete ?? () {},
        ),
      ),
    );

ProjectPhase _active() => kPhases()[2];

void main() {
  testResponsive('PhaseCard closed', () => _card(_active()));
  testResponsive('PhaseCard open', () => _card(_active(), open: true));
  testResponsive(
    'PhaseCard with a long name',
    () => _card(
      kPhase('long', 'Pull the old vanity, cap the supply lines and haul everything away',
          1,
          start: DateTime(2026, 9, 28), end: DateTime(2026, 10, 23), budget: 6000),
      open: true,
    ),
  );

  testWidgets('closed row: number left of the name, chevron at the right edge',
      (tester) async {
    await pumpScreen(tester, () => _card(_active()), viewport: kViewports[1]);
    final number = tester.getTopLeft(find.text('03'));
    final name = tester.getTopLeft(find.text('Tile & fixtures'));
    final chevron = tester.getCenter(find.byIcon(Icons.keyboard_arrow_down_rounded));
    expect(number.dx, lessThan(name.dx));
    expect(chevron.dx, greaterThan(kViewports[1].size.width / 2));
    expect(kViewports[1].size.width - chevron.dx, lessThan(40));
  });

  testWidgets('open row: Delete sits right of Edit details', (tester) async {
    await pumpScreen(tester, () => _card(_active(), open: true), viewport: kViewports[1]);
    final edit = tester.getCenter(find.text('Edit details'));
    final delete = tester.getCenter(find.text('Delete'));
    expect(delete.dx, greaterThan(edit.dx));
    expect(find.text('Tiler on site Mon–Thu.'), findsOneWidget);
  });

  testWidgets('tapping the row asks to open it', (tester) async {
    var toggled = 0;
    await pumpScreen(
      tester,
      () => _card(_active(), onToggle: () => toggled++),
      viewport: kViewports[1],
    );
    await tester.tap(find.text('Tile & fixtures'));
    expect(toggled, 1);
  });

  testWidgets('status control reports the picked status', (tester) async {
    String? picked;
    await pumpScreen(
      tester,
      () => _card(_active(), open: true, onStatus: (s) => picked = s),
      viewport: kViewports[1],
    );
    await tester.tap(find.text('Skip'));
    expect(picked, 'cancelled');
    await tester.tap(find.text('Done'));
    expect(picked, 'completed');
  });

  testWidgets('a skipped phase shows SKIP and a crossed-out name', (tester) async {
    final skipped = _active().copyWith(status: 'cancelled');
    await pumpScreen(
      tester,
      () => _card(skipped, number: null),
      viewport: kViewports[1],
    );
    expect(find.text('SKIP'), findsOneWidget);
    final name = tester.widget<Text>(find.text('Tile & fixtures'));
    expect(name.style?.decoration, TextDecoration.lineThrough);
  });

  testWidgets('without notes the details say so', (tester) async {
    final bare = _active().copyWith(description: null);
    await pumpScreen(tester, () => _card(bare, open: true), viewport: kViewports[1]);
    expect(find.text('No notes yet.'), findsOneWidget);
  });
}
