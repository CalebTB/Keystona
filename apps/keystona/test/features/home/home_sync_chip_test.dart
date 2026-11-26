import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/providers/provider_retry.dart';
import 'package:keystona/core/theme/aurora_motion.dart';
import 'package:keystona/features/home/providers/home_local_store.dart';
import 'package:keystona/features/home/providers/home_offline_queue.dart';
import 'package:keystona/features/home/providers/home_user_provider.dart';
import 'package:keystona/features/home/widgets/offline/home_sync_chip.dart';
import 'package:keystona/features/home/widgets/shared/home_header.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late SharedPreferences prefs;
  late HomeOfflineQueue queue;
  final day = DateTime(2026, 11, 20);

  Future<void> mount(
    WidgetTester tester, {
    double width = 390,
    bool reduce = false,
  }) async {
    await tester.binding.setSurfaceSize(Size(width, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      ProviderScope(
        retry: noAutomaticRetry,
        overrides: [
          homeUserIdProvider.overrideWithValue('user-a'),
          homeLocalStoreProvider.overrideWith(
            (ref) async => HomeLocalStore(prefs, 'user-a'),
          ),
        ],
        child: MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(
              size: Size(width, 800),
              disableAnimations: reduce,
            ),
            child: Scaffold(
              body: Padding(
                padding: const EdgeInsets.all(20),
                child: HomeHeader(
                  eyebrow: 'SUN · OCT 4',
                  greeting: 'Good morning, Caleb.',
                  onBell: () {},
                  trailing: const HomeSyncChip(),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  Future<void> send(WidgetTester tester, Future<int> Function() run) async {
    await tester.runAsync(() async {
      await run();
      // Let the broadcast stream deliver its last events.
      await Future<void>.delayed(const Duration(milliseconds: 20));
    });
    await tester.pump();
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    queue = HomeOfflineQueue(prefs, 'user-a');
  });

  testWidgets('no chip with an empty queue', (tester) async {
    await mount(tester);
    expect(find.byType(HomeSyncChip), findsOneWidget);
    expect(find.text(HomeSyncCopy.waiting), findsNothing);
    expect(find.text(HomeSyncCopy.synced), findsNothing);
  });

  testWidgets('a queue left from before shows "On your phone" on mount', (
    tester,
  ) async {
    await tester.runAsync(() => queue.enqueue('t1', day));
    await mount(tester);
    expect(find.text(HomeSyncCopy.waiting), findsOneWidget);
  });

  testWidgets('chip sits at the top right, left of the bell', (tester) async {
    await tester.runAsync(() => queue.enqueue('t1', day));
    await mount(tester);
    final chip = tester.getRect(find.text(HomeSyncCopy.waiting));
    final bell = tester.getRect(find.byIcon(Icons.notifications_none_rounded));
    expect(chip.right, lessThan(bell.left));
    expect(bell.right, closeTo(390 - 20, 12));
    expect(chip.center.dy, closeTo(bell.center.dy, 24));
    expect(tester.takeException(), isNull);
  });

  testWidgets('no overflow on a narrow screen with a large text scale', (
    tester,
  ) async {
    await tester.runAsync(() => queue.enqueue('t1', day));
    await mount(tester, width: 320);
    expect(find.text(HomeSyncCopy.waiting), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('every entry acked: "All synced", then the chip leaves', (
    tester,
  ) async {
    await mount(tester);
    await send(tester, () async {
      await queue.enqueue('t1', day);
      return 0;
    });
    expect(find.text(HomeSyncCopy.waiting), findsOneWidget);
    await send(tester, () => queue.replay((_) async {}, gap: Duration.zero));
    await tester.pump(AuroraMotionSync.labelIn * 2);
    await tester.pump();
    expect(find.text(HomeSyncCopy.synced), findsOneWidget);
    expect(find.text(HomeSyncCopy.waiting), findsNothing);
    await tester.pump(AuroraMotionSync.hold);
    await tester.pump(
      AuroraMotionSync.fadeOut + const Duration(milliseconds: 50),
    );
    expect(find.text(HomeSyncCopy.synced), findsNothing);
  });

  testWidgets('a rejected entry shows "Couldn’t sync", never "All synced"', (
    tester,
  ) async {
    await mount(tester);
    await send(tester, () async {
      await queue.enqueue('t1', day);
      return 0;
    });
    await send(
      tester,
      () => queue.replay(
        (_) async => throw const QueueRejection('no'),
        gap: Duration.zero,
      ),
    );
    await tester.pump(AuroraMotionSync.labelIn * 2);
    expect(find.text(HomeSyncCopy.failed), findsOneWidget);
    expect(find.text(HomeSyncCopy.synced), findsNothing);
    await tester.pump(AuroraMotionSync.hold);
    await tester.pump(
      AuroraMotionSync.fadeOut + const Duration(milliseconds: 50),
    );
    expect(find.text(HomeSyncCopy.failed), findsNothing);
  });

  testWidgets('an entry left queued stays "On your phone"', (tester) async {
    await mount(tester);
    await send(tester, () async {
      await queue.enqueue('t1', day);
      return 0;
    });
    await send(
      tester,
      () => queue.replay(
        (_) async => throw StateError('offline'),
        gap: Duration.zero,
      ),
    );
    await tester.pump(AuroraMotionSync.hold * 2);
    expect(find.text(HomeSyncCopy.waiting), findsOneWidget);
    expect(find.text(HomeSyncCopy.synced), findsNothing);
  });

  testWidgets('Undo before any sync removes the chip without "All synced"', (
    tester,
  ) async {
    await mount(tester);
    await send(tester, () async {
      await queue.enqueue('t1', day);
      return 0;
    });
    await send(tester, () async {
      await queue.remove('t1', day);
      return 0;
    });
    expect(find.text(HomeSyncCopy.waiting), findsNothing);
    expect(find.text(HomeSyncCopy.synced), findsNothing);
  });

  testWidgets('another user’s queue does not show', (tester) async {
    await mount(tester);
    final other = HomeOfflineQueue(prefs, 'user-b');
    await send(tester, () async {
      await other.enqueue('t9', day);
      return 0;
    });
    expect(find.text(HomeSyncCopy.waiting), findsNothing);
  });

  testWidgets('Reduce Motion: text only, no timers left over', (tester) async {
    await tester.runAsync(() => queue.enqueue('t1', day));
    await mount(tester, reduce: true);
    expect(find.text(HomeSyncCopy.waiting), findsOneWidget);
    await send(tester, () => queue.replay((_) async {}, gap: Duration.zero));
    expect(find.text(HomeSyncCopy.synced), findsOneWidget);
    await tester.pump(AuroraMotionSync.hold);
    await tester.pump();
    expect(find.text(HomeSyncCopy.synced), findsNothing);
  });
}
