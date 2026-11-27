import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/theme/aurora_colors.dart';
import 'package:keystona/core/widgets/offline_banner.dart';
import 'package:keystona/core/widgets/offline_copy.dart';
import 'package:keystona/features/maintenance/providers/offline_task_queue_provider.dart';
import 'package:keystona/services/providers/service_providers.dart';

class _FakeQueue extends OfflineTaskQueue {
  @override
  OfflineQueueState build() => const OfflineQueueState();

  void put(OfflineQueueState s) => state = s;
}

const _box = OfflineBanner.boxKey;

Future<StreamController<bool>> _pump(
  WidgetTester tester, {
  bool offline = true,
  bool syncsQueue = false,
  bool hardCut = false,
  bool reduceMotion = false,
}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final online = StreamController<bool>.broadcast();
  addTearDown(online.close);
  final overrides = <Override>[
    offlineTaskQueueProvider.overrideWith(_FakeQueue.new),
    isOnlineProvider.overrideWith((ref) async* {
      yield !offline;
      yield* online.stream;
    }),
  ];
  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      child: MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(disableAnimations: reduceMotion),
          child: child!,
        ),
        home: Scaffold(
          body: Column(
            children: [
              OfflineBanner(
                detail: OfflineCopy.tasks,
                syncsQueue: syncsQueue,
                hardCut: hardCut,
              ),
              const Expanded(child: Text('content')),
            ],
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
  return online;
}

void _queue(WidgetTester tester, OfflineQueueState s) =>
    (ProviderScope.containerOf(
              tester.element(find.text('content')),
            ).read(offlineTaskQueueProvider.notifier)
            as _FakeQueue)
        .put(s);

BoxDecoration _deco(WidgetTester tester) =>
    tester.widget<Container>(find.byKey(_box)).decoration! as BoxDecoration;

void main() {
  testWidgets('offline: title, second line, full width at the top', (
    tester,
  ) async {
    await _pump(tester);
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('You’re offline'), findsOneWidget);
    expect(find.text('YOUR CHANGES WILL SYNC'), findsOneWidget);
    final r = tester.getRect(find.byKey(_box));
    expect(r.left, 0);
    expect(r.width, 390);
    expect(r.top, 0);
    expect(tester.getTopLeft(find.text('content')).dy, closeTo(r.bottom, 0.01));
  });

  testWidgets('online: nothing', (tester) async {
    await _pump(tester, offline: false);
    expect(find.byKey(_box), findsNothing);
    expect(find.text('You’re offline'), findsNothing);
  });

  testWidgets('it shows and leaves with the reveal motion', (tester) async {
    final online = await _pump(tester, offline: false);
    online.add(false);
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    final partial = tester.getSize(find.byKey(_box, skipOffstage: false));
    expect(find.byKey(_box), findsOneWidget);
    // Revealing: the content below is not yet at its final place.
    final topNow = tester.getTopLeft(find.text('content')).dy;
    expect(topNow, lessThan(partial.height));
    await tester.pump(const Duration(milliseconds: 400));
    expect(
      tester.getTopLeft(find.text('content')).dy,
      closeTo(partial.height, 0.01),
    );
    online.add(true);
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byKey(_box), findsOneWidget, reason: 'still leaving');
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(_box), findsNothing);
  });

  for (final c in [
    (name: 'Reduce Motion', reduce: true, cut: false),
    (name: 'hard cut (Emergency)', reduce: false, cut: true),
  ]) {
    testWidgets('${c.name}: appears and goes in one frame', (tester) async {
      final online = await _pump(
        tester,
        offline: false,
        reduceMotion: c.reduce,
        hardCut: c.cut,
      );
      online.add(false);
      await tester.pump();
      await tester.pump();
      expect(find.byKey(_box), findsOneWidget);
      expect(tester.hasRunningAnimations, isFalse);
      online.add(true);
      await tester.pump();
      await tester.pump();
      expect(find.byKey(_box), findsNothing);
      expect(tester.hasRunningAnimations, isFalse);
    });
  }

  testWidgets('with a queue: offline, syncing N, All synced, gone', (
    tester,
  ) async {
    final online = await _pump(tester, syncsQueue: true);
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('You’re offline'), findsOneWidget);

    online.add(true);
    _queue(
      tester,
      const OfflineQueueState(phase: SyncBannerPhase.syncing, syncing: 2),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Back online · syncing 2 changes'), findsOneWidget);
    expect(find.text('You’re offline'), findsNothing);
    expect(find.text('YOUR CHANGES WILL SYNC'), findsNothing);

    _queue(tester, const OfflineQueueState(phase: SyncBannerPhase.allSynced));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('All synced'), findsOneWidget);
    expect(_deco(tester).color, AuroraColors.lime);

    _queue(tester, const OfflineQueueState());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byKey(_box), findsNothing);
    expect(find.text('All synced'), findsNothing);
  });

  testWidgets('one change reads "1 change"', (tester) async {
    await _pump(tester, offline: false, syncsQueue: true);
    _queue(
      tester,
      const OfflineQueueState(phase: SyncBannerPhase.syncing, syncing: 1),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Back online · syncing 1 change'), findsOneWidget);
  });

  testWidgets('without a queue, the sync phases are ignored', (tester) async {
    await _pump(tester, offline: false);
    _queue(
      tester,
      const OfflineQueueState(phase: SyncBannerPhase.syncing, syncing: 2),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byKey(_box), findsNothing);
  });
}
