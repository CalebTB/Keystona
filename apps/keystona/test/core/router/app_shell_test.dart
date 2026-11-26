import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:keystona/core/motion/low_power.dart';
import 'package:keystona/core/motion/motion_flags.dart';
import 'package:keystona/core/motion/motion_scope.dart';
import 'package:keystona/core/router/app_shell.dart';
import 'package:keystona/core/router/shell/docs_fly_controller.dart';
import 'package:keystona/core/theme/aurora_colors.dart';
import 'package:keystona/core/theme/aurora_motion.dart';
import 'package:keystona/core/theme/aurora_scale.dart';
import 'package:keystona/core/theme/aurora_sizes.dart';
import 'package:keystona/features/maintenance/providers/offline_task_queue_provider.dart';
import 'package:keystona/services/providers/service_providers.dart';

import '../../support/motion_harness.dart';
import '../../support/responsive_harness.dart';

class _FakeQueue extends OfflineTaskQueue {
  @override
  OfflineQueueState build() => const OfflineQueueState();

  void put(OfflineQueueState s) => state = s;
}

const _offlineText = 'Offline · your changes will sync';
const _uploadsText = 'Offline · uploads will finish when you’re back';
const _banner = ValueKey('shell-banner');

/// The real [AppShell] on a small router: five tabs, and an `/emergency` page
/// inside the Tasks branch so a banner-showing tab can sit on an Emergency path.
GoRouter _router() => GoRouter(
  initialLocation: '/home',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (_, _, shell) => AppShell(navigationShell: shell),
      branches: [
        for (final p in ['home', 'docs', 'tasks', 'projects', 'settings'])
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/$p',
                builder: (_, _) =>
                    Scaffold(body: Center(child: Text('page $p'))),
                routes: [
                  if (p == 'tasks')
                    GoRoute(
                      path: 'x',
                      builder: (_, _) => const Scaffold(body: Text('page x')),
                    ),
                ],
              ),
              if (p == 'tasks')
                GoRoute(
                  path: '/emergency',
                  builder: (_, _) =>
                      const Scaffold(body: Center(child: Text('emergency'))),
                ),
            ],
          ),
      ],
    ),
  ],
);

class _Rig {
  _Rig(this.router, this.online);
  final GoRouter router;
  final StreamController<bool> online;
}

Future<_Rig> _pump(
  WidgetTester tester, {
  Size size = const Size(390, 844),
  double textScale = 1,
  bool reduceMotion = false,
  bool offline = false,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final router = _router();
  addTearDown(router.dispose);
  final online = StreamController<bool>.broadcast();
  addTearDown(online.close);
  final overrides = <Override>[
    motionFlagsProvider.overrideWithValue(const FakeMotionFlags()),
    lowPowerProvider.overrideWith(() => FixedLowPower(false)),
    offlineTaskQueueProvider.overrideWith(_FakeQueue.new),
    isOnlineProvider.overrideWith((ref) async* {
      yield !offline;
      yield* online.stream;
    }),
  ];
  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      child: MaterialApp.router(
        routerConfig: router,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
            disableAnimations: reduceMotion,
          ),
          child: MotionScope(child: child!),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
  return _Rig(router, online);
}

/// A frame to start the motion, then long enough for it to finish.
Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

ProviderContainer _container(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(AppShell)));

void _queue(WidgetTester tester, OfflineQueueState s) =>
    (_container(tester).read(offlineTaskQueueProvider.notifier) as _FakeQueue)
        .put(s);

Future<void> _go(WidgetTester tester, _Rig rig, String path) async {
  rig.router.go(path);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  tearDown(ScannedFile.reset);

  group('floating banner position', () {
    for (final viewport in activeViewports) {
      for (final scale in scalesFor(viewport)) {
        testWidgets(
          '12 from each side, 96 from the bottom, above the tab bar @ '
          '${viewport.name}, text x$scale',
          (tester) async {
            final rig = await _pump(
              tester,
              size: viewport.size,
              textScale: scale,
            );
            await _go(tester, rig, '/tasks');
            _queue(
              tester,
              const OfflineQueueState(phase: SyncBannerPhase.offline),
            );
            await tester.pump();
            await tester.pump(const Duration(milliseconds: 400));
            expect(tester.takeException(), isNull);

            final a = tester.element(find.byType(AppTabBar)).aurora;
            final banner = tester.getRect(find.byKey(_banner));
            final bar = tester.getRect(find.byType(AppTabBar));
            expect(
              banner.left,
              closeTo(a.of(AuroraMotionShell.bannerSide), 0.01),
            );
            expect(
              viewport.size.width - banner.right,
              closeTo(a.of(AuroraMotionShell.bannerSide), 0.01),
            );
            // Always clear of the tab bar, by the board's 12 pt gap.
            expect(
              bar.top - banner.bottom,
              closeTo(
                a.of(AuroraMotionShell.bannerBottom) -
                    a.of(AuroraSizes.tabBarHeight),
                0.01,
              ),
            );
            if ((bar.height - a.of(AuroraSizes.tabBarHeight)).abs() < 0.01) {
              expect(
                viewport.size.height - banner.bottom,
                closeTo(a.of(AuroraMotionShell.bannerBottom), 0.01),
              );
            }
          },
        );
      }
    }

    testWidgets('at the 390 pt reference: exactly 12 / 12 / 96', (
      tester,
    ) async {
      final rig = await _pump(tester);
      await _go(tester, rig, '/tasks');
      _queue(tester, const OfflineQueueState(phase: SyncBannerPhase.offline));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      final r = tester.getRect(find.byKey(_banner));
      expect(r.left, 12);
      expect(390 - r.right, 12);
      expect(844 - r.bottom, 96);
      expect(r.height, 40);
    });

    testWidgets('does not take taps: the tab behind it still works', (
      tester,
    ) async {
      final rig = await _pump(tester);
      await _go(tester, rig, '/tasks');
      _queue(tester, const OfflineQueueState(phase: SyncBannerPhase.offline));
      await _settle(tester);
      final r = tester.getRect(find.byKey(_banner));
      await tester.tapAt(r.center);
      expect(find.text('page tasks'), findsOneWidget);
      await tester.tap(find.text('Home'));
      await _settle(tester);
      expect(find.byKey(_banner), findsNothing);
    });
  });

  group('D9: the offline queue banner on Tasks', () {
    testWidgets('offline, then syncing, then All synced, then gone', (
      tester,
    ) async {
      final rig = await _pump(tester);
      await _go(tester, rig, '/tasks');
      expect(find.byKey(_banner), findsNothing);

      _queue(tester, const OfflineQueueState(phase: SyncBannerPhase.offline));
      await _settle(tester);
      expect(find.text(_offlineText), findsOneWidget);
      BoxDecoration deco() =>
          tester.widget<AnimatedContainer>(find.byKey(_banner)).decoration!
              as BoxDecoration;
      expect(deco().color, AuroraColors.ink);

      _queue(
        tester,
        const OfflineQueueState(phase: SyncBannerPhase.syncing, syncing: 2),
      );
      await _settle(tester);
      expect(find.text('Back online · syncing 2 changes'), findsOneWidget);
      expect(find.text(_offlineText), findsNothing);

      _queue(tester, const OfflineQueueState(phase: SyncBannerPhase.allSynced));
      await _settle(tester);
      expect(find.text('All synced'), findsOneWidget);
      expect(deco().color, AuroraColors.lime);

      _queue(tester, const OfflineQueueState());
      await _settle(tester);
      expect(find.byKey(_banner), findsNothing);
      expect(find.text('All synced'), findsNothing);
    });

    testWidgets('it leaves with motion, not in one frame', (tester) async {
      final rig = await _pump(tester);
      await _go(tester, rig, '/tasks');
      _queue(tester, const OfflineQueueState(phase: SyncBannerPhase.offline));
      await _settle(tester);
      _queue(tester, const OfflineQueueState());
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byKey(_banner), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byKey(_banner), findsNothing);
    });

    testWidgets('the queue banner is not shown on the other tabs', (
      tester,
    ) async {
      final rig = await _pump(tester);
      _queue(tester, const OfflineQueueState(phase: SyncBannerPhase.offline));
      for (final p in ['/home', '/docs', '/projects', '/settings']) {
        await _go(tester, rig, p);
        expect(find.text(_offlineText), findsNothing, reason: p);
      }
    });
  });

  group('D5: offline on Docs, one message per screen', () {
    testWidgets('Docs offline: the uploads banner, only there', (tester) async {
      final rig = await _pump(tester, offline: true);
      await _go(tester, rig, '/docs');
      expect(find.text(_uploadsText), findsOneWidget);
      for (final p in ['/home', '/tasks', '/projects', '/settings']) {
        await _go(tester, rig, p);
        expect(find.text(_uploadsText), findsNothing, reason: p);
      }
    });

    testWidgets('Docs online: nothing', (tester) async {
      final rig = await _pump(tester);
      await _go(tester, rig, '/docs');
      expect(find.byKey(_banner), findsNothing);
    });

    testWidgets('Tasks offline with an empty queue: no second message', (
      tester,
    ) async {
      final rig = await _pump(tester, offline: true);
      await _go(tester, rig, '/tasks');
      expect(find.byKey(_banner), findsNothing);
    });

    testWidgets('Home offline: the kit draws its own, the shell none', (
      tester,
    ) async {
      await _pump(tester, offline: true);
      expect(find.byKey(_banner), findsNothing);
    });

    testWidgets('coming back online takes the Docs banner away', (
      tester,
    ) async {
      final rig = await _pump(tester, offline: true);
      await _go(tester, rig, '/docs');
      expect(find.text(_uploadsText), findsOneWidget);
      rig.online.add(true);
      await tester.pump();
      await _settle(tester);
      expect(find.byKey(_banner), findsNothing);
    });

    testWidgets('a queued change on Docs shows only the uploads message', (
      tester,
    ) async {
      final rig = await _pump(tester, offline: true);
      _queue(tester, const OfflineQueueState(phase: SyncBannerPhase.offline));
      await _go(tester, rig, '/docs');
      expect(find.text(_uploadsText), findsOneWidget);
      expect(find.text(_offlineText), findsNothing);
      expect(find.byKey(_banner), findsOneWidget);
    });
  });

  group('R6: Emergency', () {
    testWidgets('over an Emergency path the banner is cut in one frame', (
      tester,
    ) async {
      final rig = await _pump(tester);
      await _go(tester, rig, '/tasks');
      _queue(tester, const OfflineQueueState(phase: SyncBannerPhase.offline));
      await _settle(tester);
      expect(find.byKey(_banner), findsOneWidget);

      rig.router.go('/emergency');
      await tester.pump();
      await tester.pump();
      expect(find.text('emergency'), findsOneWidget);
      expect(find.byKey(_banner), findsNothing, reason: 'hard cut, no fade');
    });

    testWidgets('and it does not animate in while Emergency is open', (
      tester,
    ) async {
      final rig = await _pump(tester);
      await _go(tester, rig, '/emergency');
      _queue(tester, const OfflineQueueState(phase: SyncBannerPhase.offline));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byKey(_banner), findsNothing);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('it comes back with its normal motion when Emergency closes', (
      tester,
    ) async {
      final rig = await _pump(tester);
      await _go(tester, rig, '/emergency');
      _queue(tester, const OfflineQueueState(phase: SyncBannerPhase.offline));
      await _settle(tester);
      rig.router.go('/tasks');
      await _settle(tester);
      expect(find.byKey(_banner), findsOneWidget);
    });
  });

  group('C4: the Docs tab', () {
    Finder badge(String n) =>
        find.descendant(of: find.byType(AppTabBar), matching: find.text(n));

    testWidgets('a saved scan with no snapshot: badge, no flight', (
      tester,
    ) async {
      await _pump(tester);
      expect(badge('1'), findsNothing);
      _container(tester).read(shellDocsFlyProvider).scanSaved(null);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(badge('1'), findsOneWidget);
      // Sits at the icon's top right.
      final docs = tester.getRect(find.bySemanticsLabel('Docs'));
      final b = tester.getRect(badge('1'));
      expect(b.center.dx, greaterThan(docs.center.dx));
      expect(b.center.dy, lessThan(docs.center.dy));
    });

    testWidgets('with a snapshot the page flies first, then badge and bump', (
      tester,
    ) async {
      await _pump(tester);
      _container(
        tester,
      ).read(shellDocsFlyProvider).scanSaved(File('/nonexistent/page.jpg'));
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.byType(Image), findsOneWidget, reason: 'the page in flight');
      expect(badge('1'), findsNothing, reason: 'it has not landed yet');
      await tester.pump(AuroraMotionShell.flyDuration);
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.byType(Image), findsNothing);
      expect(badge('1'), findsOneWidget);
      // The icon bumps to 1.3 on landing.
      await tester.pump(AuroraMotionShell.bumpUp);
      final scales = tester
          .widgetList<Transform>(
            find.descendant(
              of: find.byType(AppTabBar),
              matching: find.byType(Transform),
            ),
          )
          .map((t) => t.transform.getMaxScaleOnAxis());
      expect(scales.any((s) => s > 1.2), isTrue);
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('the flight ends at the Docs icon', (tester) async {
      await _pump(tester);
      _container(
        tester,
      ).read(shellDocsFlyProvider).scanSaved(File('/nonexistent/page.jpg'));
      await tester.pump();
      await tester.pump();
      await tester.pump(AuroraMotionShell.flyDuration * 0.9);
      final page = tester.getRect(find.byType(Image));
      final docs = tester.getRect(find.bySemanticsLabel('Docs'));
      expect((page.center - docs.center).distance, lessThan(docs.width));
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('Reduce Motion: the badge only, no flight', (tester) async {
      await _pump(tester, reduceMotion: true);
      _container(
        tester,
      ).read(shellDocsFlyProvider).scanSaved(File('/nonexistent/page.jpg'));
      await tester.pump();
      expect(find.byType(Image), findsNothing);
      expect(badge('1'), findsOneWidget);
      for (final s in tester.widgetList<Transform>(
        find.descendant(
          of: find.byType(AppTabBar),
          matching: find.byType(Transform),
        ),
      )) {
        expect(s.transform.getMaxScaleOnAxis(), lessThanOrEqualTo(1.0));
      }
    });

    testWidgets('showing the Docs tab clears the badge', (tester) async {
      final rig = await _pump(tester);
      _container(tester).read(shellDocsFlyProvider).scanSaved(null);
      await tester.pump(const Duration(milliseconds: 400));
      expect(badge('1'), findsOneWidget);
      await _go(tester, rig, '/docs');
      expect(badge('1'), findsNothing);
    });

    testWidgets('tapping the Docs tab clears it too', (tester) async {
      await _pump(tester);
      _container(tester).read(shellDocsFlyProvider).scanSaved(null);
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(find.bySemanticsLabel('Docs'));
      await tester.pump(const Duration(milliseconds: 400));
      expect(badge('1'), findsNothing);
    });

    testWidgets('two scans count to 2', (tester) async {
      await _pump(tester);
      final fly = _container(tester).read(shellDocsFlyProvider);
      fly.scanSaved(null);
      fly.scanSaved(null);
      await tester.pump(const Duration(milliseconds: 400));
      expect(badge('2'), findsOneWidget);
    });
  });
}
