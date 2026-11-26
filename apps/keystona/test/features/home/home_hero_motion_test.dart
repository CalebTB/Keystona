import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/features/home/models/home_snapshot.dart';
import 'package:keystona/features/home/services/home_score_service.dart';
import 'package:keystona/features/home/widgets/overdue/health_pip.dart';
import 'package:keystona/features/home/widgets/shared/home_hero.dart';
import 'package:keystona/features/home/widgets/shared/home_rings_painter.dart';

HomeScore _score(int maint, {int docs = 90, int emerg = 80}) => HomeScore(
  composite: 70,
  maint: maint,
  docs: docs,
  emerg: emerg,
  trendDelta: 1,
  propertyAgeDays: 400,
  withheld: false,
);

Widget _hero(HomeScore s, {bool dim = false, bool reduce = false}) =>
    MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: reduce),
        child: Scaffold(
          body: SingleChildScrollView(
            child: HomeHero(
              score: HomeScoreService.display(s),
              rings: HomeScoreService.ringFractions(s),
              eyebrow: 'HOME HEALTH',
              homeSuffix: '· 5 systems',
              dimMaintenance: dim,
              onOpenHealth: () {},
              onOpenHome: () {},
            ),
          ),
        ),
      ),
    );

HomeRingsPainter _painter(WidgetTester tester) {
  final paint = tester.widget<CustomPaint>(
    find.descendant(
      of: find.byType(HomeHero),
      matching: find.byWidgetPredicate(
        (w) => w is CustomPaint && w.painter is HomeRingsPainter,
      ),
    ),
  );
  return paint.painter! as HomeRingsPainter;
}

void main() {
  testWidgets(
    'A11 overdue: the Maintenance ring rests dimmed, first build static',
    (tester) async {
      await tester.pumpWidget(_hero(_score(48), dim: true));
      expect(_painter(tester).dim!.value, 1);
      expect(
        _painter(tester).ripple!.value,
        0,
        reason: 'nothing plays on mount',
      );
      await tester.pumpWidget(_hero(_score(48)));
      await tester.pumpAndSettle();
      expect(_painter(tester).dim!.value, 0);
    },
  );

  testWidgets('A11 overdue clears: the ring fades back, not a jump', (
    tester,
  ) async {
    await tester.pumpWidget(_hero(_score(48), dim: true));
    await tester.pumpWidget(_hero(_score(48)));
    await tester.pump(const Duration(milliseconds: 100));
    expect(_painter(tester).dim!.value, inExclusiveRange(0, 1));
    await tester.pumpAndSettle();
  });

  testWidgets('A11 a pillar going up lifts its ring and ripples', (
    tester,
  ) async {
    await tester.pumpWidget(_hero(_score(48)));
    await tester.pumpWidget(_hero(_score(60)));
    await tester.pump(const Duration(milliseconds: 100));
    final p = _painter(tester);
    expect(p.lifted, [true, false, false], reason: 'only Maintenance rose');
    expect(p.lift!.value, greaterThan(0));
    expect(p.ripple!.value, greaterThan(0));
    await tester.pump(const Duration(milliseconds: 1500));
    expect(p.lift!.value, 0, reason: 'settled');
    expect(p.ripple!.value, 1, reason: 'ripple done');
  });

  testWidgets('A11 a pillar going down does not play', (tester) async {
    await tester.pumpWidget(_hero(_score(60)));
    await tester.pumpWidget(_hero(_score(48)));
    await tester.pump(const Duration(milliseconds: 100));
    expect(_painter(tester).ripple!.value, 0);
  });

  testWidgets('A11 Reduce Motion: static end state', (tester) async {
    await tester.pumpWidget(_hero(_score(48), reduce: true));
    await tester.pumpWidget(_hero(_score(60), dim: true, reduce: true));
    await tester.pump(const Duration(milliseconds: 100));
    final p = _painter(tester);
    expect(p.ripple!.value, 0);
    expect(p.lift!.value, 0);
    expect(p.dim!.value, 1, reason: 'dimmed at once');
  });

  testWidgets('C1 the card pulses 2.5 % when the pip lands', (tester) async {
    await tester.pumpWidget(_hero(_score(48)));
    ScaleTransition card() => tester.widget<ScaleTransition>(
      find
          .descendant(
            of: find.byType(HomeHero),
            matching: find.byType(ScaleTransition),
          )
          .first,
    );
    expect(card().scale.value, 1);
    HealthPipTarget.landed();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
    expect(card().scale.value, closeTo(1.025, 0.002));
    await tester.pump(const Duration(milliseconds: 400));
    expect(card().scale.value, 1);
  });
}
