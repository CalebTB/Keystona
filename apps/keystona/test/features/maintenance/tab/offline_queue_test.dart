import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/motion/motion_loop.dart';
import 'package:keystona/core/providers/provider_retry.dart';
import 'package:keystona/core/widgets/offline_banner.dart';
import 'package:keystona/features/home/providers/home_local_store.dart';
import 'package:keystona/features/home/providers/home_offline_queue.dart';
import 'package:keystona/features/home/providers/home_task_completer_provider.dart';
import 'package:keystona/features/home/providers/home_user_provider.dart';
import 'package:keystona/features/maintenance/models/task_log_draft.dart';
import 'package:keystona/features/maintenance/providers/offline_task_queue_provider.dart';
import 'package:keystona/features/maintenance/screens/maintenance_screen.dart';
import 'package:keystona/features/maintenance/widgets/tasks_tab/offline_sync_slot.dart';
import 'package:keystona/features/maintenance/widgets/tasks_tab/tasks_scroll_page.dart';
import 'package:keystona/services/providers/service_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'tasks_test_support.dart';

class _Completer implements HomeTaskCompleter {
  final List<String> completed = [];
  final Map<String, Object> failures = {};

  @override
  Future<CompletionReceipt> complete(String taskId, DateTime on) async {
    final error = failures[taskId];
    if (error != null) throw error;
    completed.add(taskId);
    return CompletionReceipt(completionId: 'c-$taskId');
  }

  @override
  Future<void> undo(String taskId, CompletionReceipt receipt) async {}
}

const _hvacName = 'Replace HVAC air filter';
const _smokeName = 'Test smoke & CO detectors';
const _hvacDone = 'Mark done: $_hvacName';
const _smokeDone = 'Mark done: $_smokeName';

void main() {
  late SharedPreferences prefs;
  late StreamController<bool> online;
  late _Completer completer;
  late FakeMaintenanceTasksRepository repo;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    online = StreamController<bool>.broadcast();
    completer = _Completer();
    repo = FakeMaintenanceTasksRepository(kitTasks());
  });
  tearDown(() {
    debugMotionLoopsEnabled = false;
    online.close();
  });

  Future<void> pumpTasks(WidgetTester tester, {bool offline = true}) async {
    tallSurface(tester);
    await tester.pumpWidget(
      RoutedApp(
        home: const MaintenanceScreen(),
        overrides: [
          ...tasksOverrides(
            repo,
            online: () async* {
              yield !offline;
              yield* online.stream;
            }(),
          ),
          homeUserIdProvider.overrideWithValue('user-a'),
          homeLocalStoreProvider.overrideWith(
            (ref) async => HomeLocalStore(prefs, 'user-a'),
          ),
          homeTaskCompleterProvider.overrideWithValue(completer),
        ],
      ),
    );
    await settle(tester);
  }

  SyncBannerPhase phase(WidgetTester tester) => ProviderScope.containerOf(
    tester.element(find.byType(MaintenanceScreen)),
  ).read(offlineTaskQueueProvider).phase;

  Future<void> finish(WidgetTester tester) =>
      tester.pump(const Duration(seconds: 5));

  testWidgets('offline check queues, skips the sheet and shows the dots', (
    tester,
  ) async {
    await pumpTasks(tester);
    await tapAndSettle(tester, find.bySemanticsLabel(_hvacDone));
    expect(find.text('Nice — it’s done'), findsNothing);
    expect(repo.calls, isEmpty);
    expect(HomeOfflineQueue(prefs, 'user-a').pendingTaskIds, {'hvac'});
    expect(find.text('Done · will sync when you’re online'), findsOneWidget);
    expect(find.byType(WaitingDots), findsOneWidget);
    // One offline message: the inline banner at the top of Tasks.
    expect(find.text('You’re offline'), findsOneWidget);
    expect(find.text('YOUR CHANGES WILL SYNC'), findsOneWidget);
    expect(find.text('Offline · your changes will sync'), findsNothing);
    await finish(tester);
  });

  testWidgets('the dots loop when loops are on', (tester) async {
    debugMotionLoopsEnabled = true;
    await pumpTasks(tester);
    await tester.tap(find.bySemanticsLabel(_hvacDone));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    double first() => tester
        .widgetList<Opacity>(
          find.descendant(
            of: find.byType(WaitingDots),
            matching: find.byType(Opacity),
          ),
        )
        .first
        .opacity;
    final a = first();
    await tester.pump(const Duration(milliseconds: 400));
    expect(first(), isNot(a));
    debugMotionLoopsEnabled = false;
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('reconnect sends in order, turns lime, then All synced', (
    tester,
  ) async {
    await pumpTasks(tester);
    await tapAndSettle(tester, find.bySemanticsLabel(_hvacDone));
    await tapAndSettle(tester, find.bySemanticsLabel(_smokeDone));
    expect(find.byType(WaitingDots), findsNWidgets(2));
    online.add(true);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(completer.completed, ['hvac']);
    expect(
      phase(tester),
      SyncBannerPhase.syncing,
      reason: 'the inline banner reads this phase',
    );
    expect(find.text('Back online · syncing 2 changes'), findsOneWidget);
    // Lime only after the server acknowledged it; the other still waits.
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Done · synced'), findsOneWidget);
    expect(find.byType(WaitingDots), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 400));
    expect(completer.completed, ['hvac', 'smoke']);
    await tester.pump(const Duration(milliseconds: 100));
    // The lime "All synced" banner follows this phase, which only turns after
    // the real acks.
    expect(phase(tester), SyncBannerPhase.allSynced);
    expect(find.text('All synced'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 150)); // the copy swap
    expect(find.text('Back online · syncing 2 changes'), findsNothing);
    expect(HomeOfflineQueue(prefs, 'user-a').all(), isEmpty);
    await finish(tester);
    await tester.pump(); // the banner starts to leave
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('All synced'), findsNothing);
    expect(find.byKey(OfflineBanner.boxKey), findsNothing);
  });

  testWidgets('the banner sits at the top of Tasks, full width, once', (
    tester,
  ) async {
    phoneSurface(tester);
    await tester.pumpWidget(
      RoutedApp(
        home: const MaintenanceScreen(),
        overrides: [
          ...tasksOverrides(repo, online: Stream<bool>.value(false)),
          homeUserIdProvider.overrideWithValue('user-a'),
          homeLocalStoreProvider.overrideWith(
            (ref) async => HomeLocalStore(prefs, 'user-a'),
          ),
          homeTaskCompleterProvider.overrideWithValue(completer),
        ],
      ),
    );
    await settle(tester);
    final r = tester.getRect(find.byKey(OfflineBanner.boxKey));
    expect(find.byKey(OfflineBanner.boxKey), findsOneWidget);
    expect(r.left, 0);
    expect(r.width, 390);
    expect(r.top, lessThan(100), reason: 'above the content');
    expect(
      tester.getTopLeft(find.byType(TasksScrollPage)).dy,
      closeTo(r.bottom, 0.01),
      reason: 'the content starts under the banner',
    );
    await finish(tester);
  });

  testWidgets('a rejected sync puts the row back and says so', (tester) async {
    completer.failures['hvac'] = const QueueRejection('gone');
    await pumpTasks(tester);
    await tapAndSettle(tester, find.bySemanticsLabel(_hvacDone));
    online.add(true);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Couldn’t sync · Try again'), findsOneWidget);
    expect(find.byType(WaitingDots), findsNothing);
    expect(find.text('Done · will sync when you’re online'), findsNothing);
    expect(HomeOfflineQueue(prefs, 'user-a').all(), isEmpty);
    expect(find.text(_hvacName), findsOneWidget);
    await finish(tester);
  });

  testWidgets('a network failure keeps the dots (still queued)', (
    tester,
  ) async {
    completer.failures['hvac'] = Exception('socket');
    await pumpTasks(tester);
    await tapAndSettle(tester, find.bySemanticsLabel(_hvacDone));
    online.add(true);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(WaitingDots), findsOneWidget);
    expect(HomeOfflineQueue(prefs, 'user-a').pendingTaskIds, {'hvac'});
    await finish(tester);
  });

  testWidgets('tapping the check of a waiting row takes it back', (
    tester,
  ) async {
    await pumpTasks(tester);
    await tapAndSettle(tester, find.bySemanticsLabel(_hvacDone));
    await tapAndSettle(tester, find.bySemanticsLabel(_hvacDone));
    expect(find.byType(WaitingDots), findsNothing);
    expect(HomeOfflineQueue(prefs, 'user-a').all(), isEmpty);
    await finish(tester);
  });

  group('per user', () {
    test('sign-out clears the queue', () async {
      await HomeOfflineQueue(prefs, 'user-a').enqueue('hvac', DateTime(2026));
      await HomeLocalStore.clearFor(prefs, 'user-a');
      expect(HomeOfflineQueue(prefs, 'user-a').all(), isEmpty);
    });

    test('the view resets when the signed-in user changes', () async {
      String? user = 'user-a';
      final container = ProviderContainer(
        retry: noAutomaticRetry,
        overrides: [
          homeUserIdProvider.overrideWith((ref) => user),
          homeLocalStoreProvider.overrideWith((ref) async {
            final id = ref.watch(homeUserIdProvider);
            return id == null ? null : HomeLocalStore(prefs, id);
          }),
          homeTaskCompleterProvider.overrideWithValue(completer),
          isOnlineProvider.overrideWith((ref) => Stream.value(false)),
        ],
      );
      addTearDown(container.dispose);
      container.listen(offlineTaskQueueProvider, (_, _) {});
      await container.read(homeLocalStoreProvider.future);
      await container
          .read(offlineTaskQueueProvider.notifier)
          .enqueue('hvac', DateTime(2026, 10, 4));
      await Future<void>.delayed(Duration.zero);
      expect(container.read(offlineTaskQueueProvider).queued, {'hvac'});
      user = null;
      container.invalidate(homeUserIdProvider);
      await Future<void>.delayed(Duration.zero);
      expect(container.read(offlineTaskQueueProvider).queued, isEmpty);
    });
  });
}
