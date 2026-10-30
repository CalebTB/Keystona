import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/features/home/models/home_snapshot.dart';
import 'package:keystona/features/home/services/home_greeting.dart';
import 'package:keystona/features/home/services/home_state_service.dart';
import 'package:keystona/features/home/services/home_subtitle_service.dart';

import '../../support/home_fixtures.dart';

HomeSubtitle subtitle(HomeSnapshot s, {Set<String> hidden = const {}}) =>
    HomeSubtitleService.build(
      s,
      HomeStateService.select(s),
      hiddenBannerIds: hidden,
    );

void main() {
  group('subtitle: kit lines', () {
    test('day one shows the address', () {
      expect(subtitle(HomeFixtures.emptyPlain()).text, '1428 Elm Hollow');
    });
    test('mid setup', () {
      expect(subtitle(HomeFixtures.midSetup()).text, 'Let’s set up your home');
    });
    test('sparse is the season', () {
      expect(
        subtitle(HomeFixtures.sparse()).text,
        'Fall prep season — 2 tasks on deck',
      );
    });
    test('healthy counts the overdue task and the "1 more" item', () {
      expect(subtitle(HomeFixtures.healthy()).text, '2 things need attention');
    });
    test('needs attention counts overdue tasks only', () {
      expect(
        subtitle(HomeFixtures.needsAttention()).text,
        '3 tasks need attention',
      );
    });
    test('at risk is coral', () {
      final s = subtitle(HomeFixtures.atRisk());
      expect(s.text, 'Your home needs attention — 8 tasks overdue');
      expect(s.urgent, isTrue);
    });
    test('returning counts tasks that came due', () {
      expect(
        subtitle(HomeFixtures.returning()).text,
        '3 tasks came due while you were away',
      );
    });
  });

  group('subtitle: priority', () {
    final calm = HomeFixtures.healthy().copyWith(
      overdue: const [],
      moreLabel: null,
      banners: const [],
    );

    test('one overdue alone names the task', () {
      final s = HomeFixtures.healthy().copyWith(moreLabel: null);
      expect(subtitle(s).text, 'Clean gutters & downspouts is 6 days overdue');
    });

    test('hidden banners do not count', () {
      final s = HomeFixtures.needsAttention().copyWith(
        overdue: HomeFixtures.needsAttention().overdue.take(1).toList(),
        score: HomeFixtures.healthy().score,
      );
      expect(subtitle(s).text, '2 things need attention');
      expect(
        subtitle(s, hidden: {'insurance'}).text,
        'Clean gutters & downspouts is 6 days overdue',
      );
    });

    test('banner alone', () {
      expect(
        subtitle(
          calm.copyWith(banners: const [HomeFixtures.emergencyInfo]),
        ).text,
        '1 thing needs attention',
      );
    });

    test('active project beats season', () {
      final s = calm.copyWith(
        activeProjectName: 'Bathroom reno',
        activeProjectPercent: 58,
        seasonName: 'fall',
        seasonTaskCount: 3,
      );
      expect(subtitle(s).text, 'Bathroom reno is 58% complete');
    });

    test('season, then the generic line, then nothing', () {
      expect(
        subtitle(calm.copyWith(seasonName: 'spring', seasonTaskCount: 3)).text,
        'Spring prep season — 3 tasks on deck',
      );
      expect(subtitle(calm).text, 'Your home is looking good');
      expect(
        subtitle(
          calm.copyWith(score: const HomeScore(composite: 60, withheld: false)),
        ).text,
        '',
      );
    });
  });

  group('greeting', () {
    DateTime at(int h) => DateTime(2026, 10, 4, h);
    test('time of day', () {
      expect(HomeGreeting.timeOfDay(at(5)), 'Good morning');
      expect(HomeGreeting.timeOfDay(at(11)), 'Good morning');
      expect(HomeGreeting.timeOfDay(at(12)), 'Good afternoon');
      expect(HomeGreeting.timeOfDay(at(16)), 'Good afternoon');
      expect(HomeGreeting.timeOfDay(at(17)), 'Good evening');
      expect(HomeGreeting.timeOfDay(at(23)), 'Good evening');
      expect(HomeGreeting.timeOfDay(at(3)), 'Good evening');
    });
    test('state lines', () {
      expect(
        HomeGreeting.line(
          state: HomeState.emptyPlain,
          now: at(9),
          name: 'Caleb',
        ),
        'Welcome, Caleb.',
      );
      expect(
        HomeGreeting.line(
          state: HomeState.returning,
          now: at(9),
          name: 'Caleb',
        ),
        'Welcome back, Caleb.',
      );
      expect(
        HomeGreeting.line(state: HomeState.healthy, now: at(9), name: 'Caleb'),
        'Good morning, Caleb.',
      );
    });
  });
}
