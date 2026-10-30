import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/features/home/models/home_snapshot.dart';
import 'package:keystona/features/home/services/home_score_service.dart';

void main() {
  test('composite weights: 50 / 30 / 20', () {
    expect(HomeScoreService.composite(78, 91, 80), 82);
    expect(HomeScoreService.composite(41, 91, 80), 64);
    expect(HomeScoreService.composite(100, 100, 100), 100);
    expect(HomeScoreService.composite(0, 0, 0), 0);
  });

  test('withheld under 30 days', () {
    expect(HomeScoreService.isWithheld(29), isTrue);
    expect(HomeScoreService.isWithheld(30), isFalse);
  });

  group('display', () {
    test('scored with a rising trend', () {
      final d = HomeScoreService.display(
        const HomeScore(
          composite: 82,
          maint: 78,
          docs: 91,
          emerg: 80,
          trendDelta: 4,
          propertyAgeDays: 400,
          withheld: false,
        ),
      );
      expect(d.number, 82);
      expect(d.trendLabel, '↗ +4');
      expect(d.trend, ScoreTrend.up);
      expect(d.pillars, 'MAINT 78 · DOCS 91 · EMERG 80');
      expect(d.caption, isNull);
    });

    test('falling trend uses a real minus', () {
      final d = HomeScoreService.display(
        const HomeScore(
          composite: 34,
          maint: 18,
          docs: 52,
          emerg: 40,
          trendDelta: -27,
          propertyAgeDays: 400,
          withheld: false,
        ),
      );
      expect(d.trendLabel, '↘ −27');
      expect(d.trend, ScoreTrend.down);
    });

    test('flat trend', () {
      final d = HomeScoreService.display(
        const HomeScore(
          composite: 70,
          trendDelta: 0,
          propertyAgeDays: 90,
          withheld: false,
        ),
      );
      expect(d.trend, ScoreTrend.flat);
    });

    test('first days: dash and FIRST 30 DAYS, pillars still show', () {
      final d = HomeScoreService.display(
        const HomeScore(emerg: 20, propertyAgeDays: 5),
      );
      expect(d.number, isNull);
      expect(d.caption, 'FIRST 30 DAYS');
      expect(d.trendLabel, isNull);
      expect(d.pillars, 'MAINT 0 · DOCS 0 · EMERG 20');
    });

    test('later days count up to 30', () {
      final d = HomeScoreService.display(
        const HomeScore(maint: 100, docs: 27, emerg: 20, propertyAgeDays: 19),
      );
      expect(d.number, isNull);
      expect(d.caption, 'DAY 19 OF 30');
    });

    test('a trend never shows while withheld', () {
      final d = HomeScoreService.display(
        const HomeScore(trendDelta: 5, propertyAgeDays: 10),
      );
      expect(d.trendLabel, isNull);
    });

    test('the server flag and the day count both withhold', () {
      expect(
        HomeScoreService.display(
          const HomeScore(composite: 50, propertyAgeDays: 40),
        ).number,
        isNull,
      );
      expect(
        HomeScoreService.display(
          const HomeScore(composite: 50, propertyAgeDays: 10, withheld: false),
        ).number,
        isNull,
      );
    });
  });

  test('ring fractions follow the pillars', () {
    expect(
      HomeScoreService.ringFractions(
        const HomeScore(maint: 78, docs: 91, emerg: 80),
      ),
      [0.78, 0.91, 0.8],
    );
  });
}
