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
import 'package:keystona/core/theme/aurora_motion.dart';
import 'package:keystona/features/maintenance/providers/offline_task_queue_provider.dart';
import 'package:keystona/services/providers/service_providers.dart';

import '../../support/motion_harness.dart';

class _FakeQueue extends OfflineTaskQueue {
  @override
  OfflineQueueState build() => const OfflineQueueState();

  void put(OfflineQueueState s) => state = s;
}

const _offlineText = 'Offline · your changes will sync';
const _uploadsText = 'Offline · uploads will finish when you’re back';
const _banner = ValueKey('shell-banner'); // the old pill: must be gone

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

  group('one offline indicator: no floating pill in the shell', () {
    testWidgets('offline and queued, on every tab: no pill, no shell banner', (
      tester,
    ) async {
      final rig = await _pump(tester, offline: true);
      _queue(tester, const OfflineQueueState(phase: SyncBannerPhase.offline));
      for (final p in ['/home', '/docs', '/tasks', '/projects', '/settings']) {
        await _go(tester, rig, p);
        expect(find.byKey(_banner), findsNothing, reason: p);
        expect(find.text(_offlineText), findsNothing, reason: p);
        expect(find.text(_uploadsText), findsNothing, reason: p);
      }
    });

    testWidgets('syncing and All synced are not drawn by the shell', (
      tester,
    ) async {
      final rig = await _pump(tester);
      await _go(tester, rig, '/tasks');
      _queue(
        tester,
        const OfflineQueueState(phase: SyncBannerPhase.syncing, syncing: 2),
      );
      await _settle(tester);
      expect(find.text('Back online · syncing 2 changes'), findsNothing);
      _queue(tester, const OfflineQueueState(phase: SyncBannerPhase.allSynced));
      await _settle(tester);
      expect(find.text('All synced'), findsNothing);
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
