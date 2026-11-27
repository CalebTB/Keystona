import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/widgets/offline_banner.dart';
import 'package:keystona/core/widgets/aurora/aurora_reveal.dart';
import 'package:keystona/features/home/models/home_snapshot.dart';
import 'package:keystona/features/home/providers/home_provider.dart';
import 'package:keystona/features/home/widgets/shared/home_skeleton.dart';
import 'package:keystona/features/home/providers/home_local_store.dart';
import 'package:keystona/features/home/providers/home_repository_provider.dart';
import 'package:keystona/features/home/providers/home_snapshot_overlay.dart';
import 'package:keystona/features/home/providers/home_task_completer_provider.dart';
import 'package:keystona/features/home/providers/home_user_provider.dart';
import 'package:keystona/features/home/providers/time_zone_sync_provider.dart';
import 'package:keystona/features/home/services/time_zone_sync.dart';
import 'package:keystona/features/home/screens/home_screen.dart';
import 'package:keystona/features/maintenance/models/task_log_draft.dart';
import 'package:keystona/features/report/providers/report_services_provider.dart';
import 'package:keystona/features/report/services/report_refresher.dart';
import 'package:keystona/services/providers/service_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/fake_home_repository.dart';
import '../../support/home_fixtures.dart';
import '../../support/responsive_harness.dart';

class _FakeRefresher implements ReportRefresher {
  _FakeRefresher({this.throws = false});
  final bool throws;
  final List<String> calls = [];

  @override
  Future<RefreshOutcome> maybeRefresh(String propertyId) async {
    calls.add(propertyId);
    if (throws) throw StateError('offline');
    return RefreshOutcome.skipped;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeZone implements DeviceTimeZoneSource, ProfileTimeZoneStore {
  _FakeZone({this.storedZone});
  final String device = 'America/New_York';
  String? storedZone;
  bool failWrite = false;
  int writes = 0;

  @override
  Future<String> current() async => device;
  @override
  Future<String?> stored() async => storedZone;
  @override
  Future<void> save(String zone) async {
    if (failWrite) throw StateError('offline');
    writes++;
    storedZone = zone;
  }
}

class _FakeCompleter implements HomeTaskCompleter {
  _FakeCompleter(this.repo) : _original = repo.snapshot;

  /// The database: a logged completion leaves the overdue list, as it does
  /// when Home reconciles after a write.
  final FakeHomeRepository repo;
  final HomeSnapshot _original;
  final List<String> completed = [];
  final List<String> undone = [];
  Object? failWith;

  @override
  Future<CompletionReceipt> complete(String taskId, DateTime on) async {
    final error = failWith;
    if (error != null) throw error;
    completed.add(taskId);
    repo.snapshot = HomeSnapshotOverlay.withoutTask(
      repo.snapshot,
      taskId,
      DateTime(2026, 10, 4),
    );
    return CompletionReceipt(completionId: 'c-$taskId');
  }

  @override
  Future<void> undo(String taskId, CompletionReceipt receipt) async {
    undone.add(taskId);
    repo.snapshot = _original;
  }
}

/// Lets async providers resolve without waiting for the endless pulse dot.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Holds the first load until [gate] completes (C10 tests).
class _GatedRepo extends FakeHomeRepository {
  _GatedRepo(super.snapshot);
  final gate = Completer<void>();

  @override
  Future<HomeSnapshot> loadSnapshot() async {
    await gate.future;
    return super.loadSnapshot();
  }
}

class _Harness {
  _Harness(
    HomeSnapshot snapshot, {
    this.online = true,
    FakeHomeRepository? repo,
  }) : repo = repo ?? FakeHomeRepository(snapshot);

  final FakeHomeRepository repo;
  late final _FakeCompleter completer = _FakeCompleter(repo);
  final bool online;
  final refresher = _FakeRefresher();
  final zone = _FakeZone(storedZone: 'America/Chicago');
  _FakeRefresher? override;
  late SharedPreferences prefs;

  Future<void> init() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  }

  Widget wrap(Widget app) => ProviderScope(
    overrides: [
      homeRepositoryProvider.overrideWithValue(repo),
      homeTaskCompleterProvider.overrideWithValue(completer),
      homeUserIdProvider.overrideWithValue('user-a'),
      homeLocalStoreProvider.overrideWith(
        (ref) async => HomeLocalStore(prefs, 'user-a'),
      ),
      timeZoneSyncProvider.overrideWithValue(
        TimeZoneSync(device: zone, store: zone),
      ),
      reportRefresherProvider.overrideWithValue(override ?? refresher),
      isOnlineProvider.overrideWith((ref) => Stream.value(online)),
    ],
    child: app,
  );

  Future<void> pump(
    WidgetTester tester, {
    TestViewport? viewport,
    double textScale = 1.0,
  }) async {
    await pumpScreen(
      tester,
      // The app shell supplies the Scaffold the toasts need.
      () => const Scaffold(body: HomeScreen()),
      viewport: viewport ?? kViewports[1],
      textScale: textScale,
      wrap: wrap,
    );
    await settle(tester);
  }
}

void main() {
  for (final entry in {
    'healthy': HomeFixtures.healthy(),
    'offline': HomeFixtures.offline(),
  }.entries) {
    for (final viewport in activeViewports) {
      for (final scale in scalesFor(viewport)) {
        testWidgets('${entry.key} fits @ ${viewport.name}, text x$scale', (
          tester,
        ) async {
          final h = _Harness(entry.value, online: entry.key == 'healthy');
          await h.init();
          await h.pump(tester, viewport: viewport, textScale: scale);
          expect(find.text('Good morning, Caleb.'), findsOneWidget);
          expect(find.text('DO THIS NEXT'), findsOneWidget);
          expect(tester.takeException(), isNull);
        });
      }
    }
  }

  group('report refresh', () {
    testWidgets('runs once per open with the property id', (tester) async {
      final h = _Harness(HomeFixtures.healthy());
      await h.init();
      await h.pump(tester);
      expect(h.refresher.calls, ['property-1']);
    });

    testWidgets('a failure never reaches the UI', (tester) async {
      final h = _Harness(HomeFixtures.healthy());
      h.override = _FakeRefresher(throws: true);
      await h.init();
      await h.pump(tester);
      expect(h.override!.calls, ['property-1']);
      expect(tester.takeException(), isNull);
    });
  });

  group('positions (390x844)', () {
    testWidgets('Mark done is left of Not now, which hugs the card edge', (
      tester,
    ) async {
      final h = _Harness(HomeFixtures.healthy());
      await h.init();
      await h.pump(tester);
      final done = tester.getRect(find.text('Mark done'));
      final notNow = tester.getRect(find.text('Not now'));
      expect(done.center.dx, lessThan(notNow.center.dx));
      expect(notNow.right, greaterThan(300));
      expect(done.center.dy, closeTo(notNow.center.dy, 2));
    });

    testWidgets('bell at the right edge, greeting at the left', (tester) async {
      final h = _Harness(HomeFixtures.healthy());
      await h.init();
      await h.pump(tester);
      final bell = tester.getRect(find.bySemanticsLabel('Notifications'));
      final greeting = tester.getRect(find.text('Good morning, Caleb.'));
      expect(bell.right, greaterThan(360));
      expect(greeting.left, lessThan(40));
    });

    testWidgets('quick actions run Scan, Emergency, Add task left to right', (
      tester,
    ) async {
      final h = _Harness(HomeFixtures.healthy());
      await h.init();
      await h.pump(tester);
      final scan = tester.getCenter(find.text('Scan')).dx;
      final emergency = tester.getCenter(find.text('Emergency')).dx;
      final add = tester.getCenter(find.text('Add task')).dx;
      expect(scan, lessThan(emergency));
      expect(emergency, lessThan(add));
    });

    testWidgets('the card sits between the hero and the quick actions', (
      tester,
    ) async {
      final h = _Harness(HomeFixtures.healthy());
      await h.init();
      await h.pump(tester);
      final hero = tester.getRect(find.textContaining('HOME HEALTH'));
      final card = tester.getRect(find.text('DO THIS NEXT'));
      final scan = tester.getRect(find.text('Scan'));
      expect(hero.bottom, lessThan(card.top));
      expect(card.bottom, lessThan(scan.top));
    });
  });

  group('app open', () {
    testWidgets('markAppOpened is written once, not on rebuilds', (
      tester,
    ) async {
      final h = _Harness(HomeFixtures.healthy());
      await h.init();
      await h.pump(tester);
      expect(h.repo.appOpenedCalls, 1);
      // Rebuilds: a text scale change and a switch of the panel tab.
      await tester.ensureVisible(find.textContaining('Insights'));
      await tester.pump();
      await tester.tap(find.textContaining('Insights'));
      await settle(tester);
      await h.pump(tester, textScale: 1.5);
      expect(h.repo.appOpenedCalls, 1);
    });

    testWidgets('saves the device time zone once, with the app open', (
      tester,
    ) async {
      final h = _Harness(HomeFixtures.healthy());
      await h.init();
      await h.pump(tester);
      expect(h.zone.writes, 1);
      expect(h.zone.storedZone, 'America/New_York');
    });

    testWidgets('a failed time zone write never blocks Home', (tester) async {
      final h = _Harness(HomeFixtures.healthy());
      await h.init();
      h.zone.failWrite = true;
      await h.pump(tester);
      expect(find.text('Good morning, Caleb.'), findsOneWidget);
      expect(h.repo.appOpenedCalls, 1);
    });

    testWidgets('it waits for the first snapshot', (tester) async {
      final h = _Harness(HomeFixtures.healthy());
      await h.init();
      h.repo.failWith = Exception('down');
      await h.pump(tester);
      expect(h.repo.appOpenedCalls, 0);
      expect(find.text('Try again'), findsOneWidget);
    });
  });

  group('Mark done', () {
    testWidgets('online: the card goes at once and Undo comes back', (
      tester,
    ) async {
      final h = _Harness(HomeFixtures.healthy());
      await h.init();
      await h.pump(tester);
      await tester.tap(find.text('Mark done'));
      await tester.pump();
      expect(find.text('DO THIS NEXT'), findsNothing);
      await settle(tester);
      expect(h.completer.completed, ['t-gutters']);
      expect(find.text('Marked done'), findsOneWidget);
      await tester.tap(find.text('Undo'));
      await settle(tester);
      expect(h.completer.undone, ['t-gutters']);
      expect(find.text('DO THIS NEXT'), findsOneWidget);
    });

    testWidgets('a failed write puts the card back with an error', (
      tester,
    ) async {
      final h = _Harness(HomeFixtures.healthy());
      await h.init();
      h.completer.failWith = Exception('boom');
      await h.pump(tester);
      await tester.tap(find.text('Mark done'));
      await settle(tester);
      expect(find.text('DO THIS NEXT'), findsOneWidget);
      expect(find.text('Clean gutters & downspouts'), findsOneWidget);
      expect(find.text('Couldn’t mark that done'), findsOneWidget);
      expect(h.completer.completed, isEmpty);
    });

    testWidgets('one overdue task shows the card, none hides it', (
      tester,
    ) async {
      final none = HomeFixtures.healthy().copyWith(overdue: const []);
      final h = _Harness(none);
      await h.init();
      await h.pump(tester);
      expect(find.text('DO THIS NEXT'), findsNothing);
    });
  });

  group('offline', () {
    testWidgets('banner, dimmed actions and the offline note', (tester) async {
      final h = _Harness(HomeFixtures.healthy(), online: false);
      await h.init();
      await h.pump(tester);
      expect(find.text('You’re offline'), findsOneWidget);
      expect(find.textContaining('LAST SYNCED'), findsOneWidget);
      expect(
        find.text('YOU CAN STILL CHECK THINGS OFF · THEY SYNC LATER'),
        findsOneWidget,
      );
      expect(find.textContaining('1 more'), findsNothing);
      await tester.tap(find.text('Scan'));
      await settle(tester);
      expect(find.text('Connect to the internet to scan'), findsOneWidget);
      await tester.tap(find.text('Add task'));
      await settle(tester);
      expect(
        find.text('Connect to the internet to add a task'),
        findsOneWidget,
      );
    });

    testWidgets('one banner at the top, full width, with the kit line', (
      tester,
    ) async {
      final h = _Harness(HomeFixtures.healthy(), online: false);
      await h.init();
      await h.pump(tester);
      expect(find.byKey(OfflineBanner.boxKey), findsOneWidget);
      final r = tester.getRect(find.byKey(OfflineBanner.boxKey));
      expect(r.left, 0);
      expect(r.width, kViewports[1].size.width);
      expect(r.top, 0);
    });

    testWidgets('online: no banner', (tester) async {
      final h = _Harness(HomeFixtures.healthy());
      await h.init();
      await h.pump(tester);
      expect(find.byKey(OfflineBanner.boxKey), findsNothing);
    });

    testWidgets('Mark done queues, shows Done · will sync, Undo clears it', (
      tester,
    ) async {
      final h = _Harness(HomeFixtures.healthy(), online: false);
      await h.init();
      await h.pump(tester);
      await tester.tap(find.text('Mark done'));
      await settle(tester);
      expect(find.text('Done · will sync'), findsOneWidget);
      expect(
        find.text('SAVED ON THIS PHONE · SYNCS WHEN YOU’RE BACK ONLINE'),
        findsOneWidget,
      );
      expect(h.completer.completed, isEmpty);
      expect(HomeLocalStore(h.prefs, 'user-a').queue.pendingTaskIds, {
        't-gutters',
      });
      await tester.tap(find.text('Undo'));
      await settle(tester);
      expect(find.text('Mark done'), findsOneWidget);
      expect(HomeLocalStore(h.prefs, 'user-a').queue.all(), isEmpty);
    });

    testWidgets('tapping Done · will sync takes it back', (tester) async {
      final h = _Harness(HomeFixtures.healthy(), online: false);
      await h.init();
      await h.pump(tester);
      await tester.tap(find.text('Mark done'));
      await settle(tester);
      // Let the toast leave; it sits over the card's lower edge.
      await tester.pump(const Duration(seconds: 10));
      await settle(tester);
      await tester.tap(find.text('Done · will sync'));
      await settle(tester);
      expect(find.text('Mark done'), findsOneWidget);
      expect(HomeLocalStore(h.prefs, 'user-a').queue.all(), isEmpty);
    });
  });

  group('C10 skeleton to content (first load only)', () {
    double opacityOf(WidgetTester t, int index) {
      final item = find.byWidgetPredicate(
        (w) => w is AuroraRevealItem && w.index == index,
      );
      return t
          .widget<Opacity>(
            find.descendant(of: item, matching: find.byType(Opacity)).first,
          )
          .opacity;
    }

    testWidgets('skeleton first, then the reveal, then at rest', (
      tester,
    ) async {
      final repo = _GatedRepo(HomeFixtures.healthy());
      final h = _Harness(HomeFixtures.healthy(), repo: repo);
      await h.init();
      await h.pump(tester);
      expect(find.byType(HomeSkeleton), findsOneWidget);
      repo.gate.complete();
      await tester.pump();
      await tester.pump();
      expect(find.text('Good morning, Caleb.'), findsOneWidget);
      expect(opacityOf(tester, 1), lessThan(1), reason: 'reveal is playing');
      await settle(tester);
      await settle(tester);
      expect(find.byType(HomeSkeleton), findsNothing);
      expect(opacityOf(tester, 0), 1);
      expect(opacityOf(tester, 1), 1);
    });

    testWidgets('a refresh does not replay the reveal', (tester) async {
      final h = _Harness(HomeFixtures.healthy());
      await h.init();
      await h.pump(tester);
      await settle(tester);
      expect(opacityOf(tester, 1), 1);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(HomeScreen)),
      );
      unawaited(container.read(homeProvider.notifier).refresh());
      await tester.pump();
      expect(find.byType(HomeSkeleton), findsNothing);
      expect(opacityOf(tester, 0), 1);
      expect(opacityOf(tester, 1), 1);
      await settle(tester);
      expect(opacityOf(tester, 1), 1);
    });
  });
}
