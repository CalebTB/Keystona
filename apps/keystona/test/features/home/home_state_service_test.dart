import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/features/home/models/home_snapshot.dart';
import 'package:keystona/features/home/services/home_state_service.dart';

import '../../support/home_fixtures.dart';

void main() {
  group('HomeStateService.select: one fixture per state', () {
    final expected = <String, HomeState>{
      'emptyPlain': HomeState.emptyPlain,
      'midSetup': HomeState.midSetup,
      'sparse': HomeState.sparse,
      'healthy': HomeState.healthy,
      'needsAttention': HomeState.needsAttention,
      'atRisk': HomeState.atRisk,
      'returning': HomeState.returning,
      'offline': HomeState.healthy,
    };
    HomeFixtures.all().forEach((name, snapshot) {
      test(
        name,
        () => expect(HomeStateService.select(snapshot), expected[name]),
      );
    });
  });

  test('offline is an overlay, not a state', () {
    final s = HomeFixtures.offline();
    expect(HomeStateService.isOffline(s), isTrue);
    expect(HomeStateService.isOffline(HomeFixtures.healthy()), isFalse);
    expect(
      HomeStateService.select(
        HomeFixtures.needsAttention().copyWith(online: false),
      ),
      HomeState.needsAttention,
    );
  });

  group('boundaries', () {
    HomeScore score(int composite) =>
        HomeScore(composite: composite, propertyAgeDays: 400, withheld: false);

    test('one overdue with a high score stays on the tabbed screen', () {
      final s = HomeFixtures.healthy();
      expect(s.overdue.length, 1);
      expect(HomeStateService.select(s), HomeState.healthy);
    });

    test('one overdue with a score of 40 to 70 needs attention', () {
      final s = HomeFixtures.healthy().copyWith(score: score(70));
      expect(HomeStateService.select(s), HomeState.needsAttention);
    });

    test('71 with one overdue is healthy', () {
      final s = HomeFixtures.healthy().copyWith(score: score(71));
      expect(HomeStateService.select(s), HomeState.healthy);
    });

    test('two overdue needs attention whatever the score', () {
      final s = HomeFixtures.healthy().copyWith(
        overdue: HomeFixtures.needsAttention().overdue.take(2).toList(),
      );
      expect(HomeStateService.select(s), HomeState.needsAttention);
    });

    test('39 with overdue is at risk, 40 is not', () {
      final base = HomeFixtures.needsAttention();
      expect(
        HomeStateService.select(base.copyWith(score: score(39))),
        HomeState.atRisk,
      );
      expect(
        HomeStateService.select(base.copyWith(score: score(40))),
        HomeState.needsAttention,
      );
    });

    test('a withheld score is never at risk', () {
      final s = HomeFixtures.needsAttention().copyWith(
        score: const HomeScore(composite: 10, propertyAgeDays: 12),
      );
      expect(HomeStateService.select(s), HomeState.needsAttention);
    });

    test('no overdue is healthy even with a low score', () {
      final s = HomeFixtures.healthy().copyWith(
        score: score(20),
        overdue: const [],
      );
      expect(HomeStateService.select(s), HomeState.healthy);
    });

    test('returning needs more than 30 days away', () {
      final r = HomeFixtures.returning();
      expect(
        HomeStateService.select(
          r.copyWith(lastAppOpen: r.now.subtract(const Duration(days: 30))),
        ),
        isNot(HomeState.returning),
      );
      expect(
        HomeStateService.select(
          r.copyWith(lastAppOpen: r.now.subtract(const Duration(days: 31))),
        ),
        HomeState.returning,
      );
    });

    test('returning never replaces an active setup guide', () {
      final s = HomeFixtures.midSetup().copyWith(
        lastAppOpen: DateTime(2026, 6, 1),
      );
      expect(HomeStateService.select(s), HomeState.midSetup);
    });

    test('hiding the setup guide shows the normal screen', () {
      final s = HomeFixtures.sparse().copyWith(setupHidden: true);
      expect(HomeStateService.select(s), HomeState.healthy);
    });

    test('a home with no last open is not returning', () {
      expect(
        HomeStateService.select(
          HomeFixtures.healthy().copyWith(lastAppOpen: null),
        ),
        HomeState.healthy,
      );
    });

    test('hidden guide plus nothing added is not day one', () {
      final s = HomeFixtures.emptyPlain().copyWith(setupHidden: true);
      expect(HomeStateService.select(s), HomeState.healthy);
    });
  });
}
