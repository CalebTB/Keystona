import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/dev/dev_switches.dart';
import 'package:keystona/core/providers/provider_retry.dart';
import 'package:keystona/features/home/providers/home_local_store.dart';
import 'package:keystona/features/home/providers/home_offline_queue.dart';
import 'package:keystona/features/home/providers/home_user_provider.dart';
import 'package:keystona/features/maintenance/providers/offline_task_queue_provider.dart';
import 'package:keystona/features/maintenance/services/task_error_reporter.dart';
import 'package:keystona/services/connectivity_service.dart';
import 'package:keystona/services/providers/service_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../detail/task_detail_test_support.dart';

/// Reports the state it was built with and never emits a change, like the
/// real plugin on a phone whose network does not change.
class _FakeConnectivity implements Connectivity {
  _FakeConnectivity(this.current);

  List<ConnectivityResult> current;

  @override
  Future<List<ConnectivityResult>> checkConnectivity() async => current;

  @override
  Stream<List<ConnectivityResult>> get onConnectivityChanged =>
      const Stream.empty();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> _until(bool Function() done) async {
  for (var i = 0; i < 100 && !done(); i++) {
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }
}

void main() {
  late SharedPreferences prefs;
  late FakeTaskDetailRepository repo;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    // The task takes a moment to fetch, as it does over the network.
    final gate = Completer<void>();
    Future<void>.delayed(const Duration(milliseconds: 40), gate.complete);
    repo = FakeTaskDetailRepository(
      fixtureDetail(task: fixtureTask(due: daysFromToday(3))),
      fetchGate: gate,
    );
  });
  tearDown(() => TaskErrorReporter.override = null);

  /// The real completer and the real `isOnlineProvider`, over a fake plugin.
  ProviderContainer make({required bool online, bool forced = false}) {
    final container = ProviderContainer(
      retry: noAutomaticRetry,
      overrides: [
        ...taskOverrides(repo),
        homeUserIdProvider.overrideWithValue('user-a'),
        homeLocalStoreProvider.overrideWith(
          (ref) async => HomeLocalStore(prefs, 'user-a'),
        ),
        connectivityServiceProvider.overrideWithValue(
          ConnectivityService(
            connectivity: _FakeConnectivity([
              online ? ConnectivityResult.wifi : ConnectivityResult.none,
            ]),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    if (forced) {
      container.read(devSwitchesProvider.notifier).setForceOffline(true);
    }
    container.listen(offlineTaskQueueProvider, (_, _) {});
    return container;
  }

  Future<void> queue() =>
      HomeOfflineQueue(prefs, 'user-a').enqueue('t1', DateTime(2026, 10, 4));

  test('launching online with a waiting check-off syncs it', () async {
    await queue();
    final container = make(online: true);
    await _until(() => repo.inserted.isNotEmpty);
    expect(repo.inserted, hasLength(1));
    await _until(
      () =>
          container.read(offlineTaskQueueProvider).phase ==
          SyncBannerPhase.allSynced,
    );
    expect(
      container.read(offlineTaskQueueProvider).phase,
      SyncBannerPhase.allSynced,
    );
    expect(HomeOfflineQueue(prefs, 'user-a').all(), isEmpty);
  });

  test('Force offline off syncs the waiting check-offs', () async {
    await queue();
    final container = make(online: true, forced: true);
    await _until(
      () =>
          container.read(offlineTaskQueueProvider).phase ==
          SyncBannerPhase.offline,
    );
    expect(repo.inserted, isEmpty);
    expect(
      container.read(offlineTaskQueueProvider).phase,
      SyncBannerPhase.offline,
    );

    container.read(devSwitchesProvider.notifier).setForceOffline(false);
    await _until(() => repo.inserted.isNotEmpty);
    expect(repo.inserted, hasLength(1));
    await _until(
      () =>
          container.read(offlineTaskQueueProvider).phase ==
          SyncBannerPhase.allSynced,
    );
    expect(
      container.read(offlineTaskQueueProvider).phase,
      SyncBannerPhase.allSynced,
    );
  });

  test('launching offline waits, and does not send', () async {
    await queue();
    final container = make(online: false);
    await _until(
      () =>
          container.read(offlineTaskQueueProvider).phase ==
          SyncBannerPhase.offline,
    );
    expect(
      container.read(offlineTaskQueueProvider).phase,
      SyncBannerPhase.offline,
    );
    expect(repo.inserted, isEmpty);
  });

  test('a failed send is reported, and the entry stays queued', () async {
    final reported = <String>[];
    TaskErrorReporter.override = (_, _, where) => reported.add(where);
    repo.failInsert = true;
    await queue();
    final container = make(online: true);
    await _until(() => reported.isNotEmpty);
    expect(reported, ['offline_queue_replay']);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(HomeOfflineQueue(prefs, 'user-a').pendingTaskIds, {'t1'});
    expect(container.read(offlineTaskQueueProvider).queued, {'t1'});
  });
}
