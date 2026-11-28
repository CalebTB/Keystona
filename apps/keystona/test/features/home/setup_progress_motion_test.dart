import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/features/home/models/home_snapshot.dart';
import 'package:keystona/features/home/services/setup_play_service.dart';
import 'package:keystona/features/home/services/setup_steps_service.dart';
import 'package:keystona/features/home/widgets/setup/get_set_up_panel.dart';
import 'package:keystona/features/home/widgets/setup/setup_copy.dart';
import 'package:keystona/features/home/widgets/setup/setup_progress_bar.dart';
import 'package:keystona/features/home/widgets/setup/setup_step_circle.dart';

List<SetupStep> _steps(int done) {
  final base = SetupStepsService.dayOne();
  return [
    for (var i = 0; i < base.length; i++) base[i].copyWith(done: i < done),
  ];
}

/// The play for steps `from` to `to - 1` turning done.
SetupPlay _play(int from, int to, {bool finish = false}) {
  final base = SetupStepsService.dayOne();
  return SetupPlay(
    fresh: {for (var i = from; i < to; i++) base[i].id},
    fromFraction: from / base.length,
    finish: finish,
  );
}

Widget _panel(List<SetupStep> steps, {bool reduce = false, SetupPlay? play}) =>
    MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: reduce),
        child: Scaffold(
          body: SingleChildScrollView(
            child: GetSetUpPanel(
              steps: steps,
              play: play,
              onStep: (_) {},
              onSeeHome: () {},
            ),
          ),
        ),
      ),
    );

Finder _barOpacities() => find.descendant(
  of: find.byType(SetupProgressBar),
  matching: find.byType(Opacity),
);

List<double> _checkScales(WidgetTester tester) => [
  for (final w in tester.widgetList<ScaleTransition>(
    find.descendant(
      of: find.byType(SetupStepCircle),
      matching: find.byType(ScaleTransition),
    ),
  ))
    w.scale.value,
];

void main() {
  testWidgets('a newly done step circle pops its check, then rests', (
    tester,
  ) async {
    await tester.pumpWidget(_panel(_steps(1)));
    expect(_checkScales(tester), [1.0]);
    await tester.pumpWidget(_panel(_steps(2), play: _play(1, 2)));
    await tester.pump(const Duration(milliseconds: 20));
    final mid = _checkScales(tester);
    expect(mid.first, 1.0);
    expect(mid.last, lessThan(1.0));
    await tester.pumpAndSettle();
    expect(_checkScales(tester), [1.0, 1.0]);
  });

  testWidgets('a steps change without a play stays static', (tester) async {
    await tester.pumpWidget(_panel(_steps(1)));
    await tester.pumpWidget(_panel(_steps(2)));
    expect(_barOpacities(), findsNothing);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('first build is static: no segment motion', (tester) async {
    await tester.pumpWidget(_panel(_steps(2)));
    expect(_barOpacities(), findsNothing);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('a step completing lays its segment, then settles', (
    tester,
  ) async {
    await tester.pumpWidget(_panel(_steps(1)));
    await tester.pumpWidget(_panel(_steps(2), play: _play(1, 2)));
    await tester.pump(const Duration(milliseconds: 20));
    final laying = tester.widget<Opacity>(_barOpacities());
    expect(laying.opacity, lessThan(1));
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pumpAndSettle();
    expect(tester.widget<Opacity>(_barOpacities()).opacity, 1);
  });

  testWidgets('the last step drops the keystone, then the panel rises', (
    tester,
  ) async {
    final total = _steps(3).length;
    await tester.pumpWidget(_panel(_steps(total - 1)));
    await tester.pumpWidget(
      _panel(_steps(total), play: _play(total - 1, total, finish: true)),
    );
    await tester.pump(const Duration(milliseconds: 50));
    // The keystone segment sits above its resting place.
    final drop = tester.widget<Opacity>(_barOpacities());
    expect(drop.opacity, lessThan(1));
    final title = find.text(SetupCopy.allDoneTitle);
    expect(title, findsOneWidget);
    final panelOpacity = find.ancestor(
      of: title,
      matching: find.byType(Opacity),
    );
    expect(tester.widget<Opacity>(panelOpacity.first).opacity, 0);
    await tester.pumpAndSettle();
    expect(tester.widget<Opacity>(panelOpacity.first).opacity, 1);
    expect(find.text(SetupCopy.seeMyHome), findsOneWidget);
  });

  testWidgets('already complete on first build draws static', (tester) async {
    await tester.pumpWidget(_panel(_steps(_steps(3).length)));
    expect(_barOpacities(), findsNothing);
    expect(find.text(SetupCopy.allDoneTitle), findsOneWidget);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('Reduce Motion: completing is a static end state', (
    tester,
  ) async {
    final total = _steps(3).length;
    await tester.pumpWidget(_panel(_steps(total - 1), reduce: true));
    await tester.pumpWidget(
      _panel(
        _steps(total),
        reduce: true,
        play: _play(total - 1, total, finish: true),
      ),
    );
    await tester.pump();
    expect(_barOpacities(), findsNothing);
    expect(tester.hasRunningAnimations, isFalse);
    expect(find.text(SetupCopy.allDoneTitle), findsOneWidget);
  });
}
