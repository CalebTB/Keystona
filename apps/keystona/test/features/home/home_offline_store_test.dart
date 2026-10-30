import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/features/home/providers/home_local_store.dart';
import 'package:keystona/features/home/providers/home_offline_queue.dart';
import 'package:keystona/features/home/providers/home_snapshot_cache.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/home_fixtures.dart';

void main() {
  late SharedPreferences prefs;
  late HomeOfflineQueue queue;
  final today = DateTime(2026, 10, 4);

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    queue = HomeOfflineQueue(prefs, 'user-a');
  });

  group('HomeOfflineQueue', () {
    test('starts empty', () {
      expect(queue.all(), isEmpty);
      expect(queue.pendingTaskIds, isEmpty);
    });

    test('enqueue is idempotent on task and day', () async {
      expect(await queue.enqueue('t1', today), isTrue);
      expect(await queue.enqueue('t1', DateTime(2026, 10, 4, 18, 30)), isFalse);
      expect(queue.all(), hasLength(1));
    });

    test('the same task on another day is a new entry', () async {
      await queue.enqueue('t1', today);
      expect(await queue.enqueue('t1', DateTime(2026, 10, 5)), isTrue);
      expect(queue.all(), hasLength(2));
      expect(queue.pendingTaskIds, {'t1'});
    });

    test('survives a restart', () async {
      await queue.enqueue('t1', today);
      final again = HomeOfflineQueue(prefs, 'user-a');
      expect(again.contains('t1'), isTrue);
      expect(again.all().single.completedOn, today);
    });

    test('remove takes one entry out', () async {
      await queue.enqueue('t1', today);
      await queue.enqueue('t2', today);
      await queue.remove('t1', today);
      expect(queue.pendingTaskIds, {'t2'});
    });

    test('replay sends oldest first and keeps failures', () async {
      await queue.enqueue('t1', today);
      await queue.enqueue('t2', today);
      await queue.enqueue('t3', today);
      final sent = <String>[];
      final synced = await queue.replay((q) async {
        if (q.taskId == 't2') throw Exception('offline again');
        sent.add(q.taskId);
      });
      expect(sent, ['t1', 't3']);
      expect(synced, 2);
      expect(queue.pendingTaskIds, {'t2'});
    });

    test('replaying an empty queue does nothing', () async {
      expect(await queue.replay((_) async => fail('nothing to send')), 0);
    });

    test('each user has their own queue; clear leaves others alone', () async {
      final other = HomeOfflineQueue(prefs, 'user-b');
      await queue.enqueue('t1', today);
      await other.enqueue('t9', today);
      expect(queue.pendingTaskIds, {'t1'});
      await queue.clear();
      expect(queue.all(), isEmpty);
      expect(other.pendingTaskIds, {'t9'});
    });

    test('a damaged value reads as empty', () async {
      await prefs.setString(HomeOfflineQueue.keyFor('user-a'), '{not json');
      expect(queue.all(), isEmpty);
    });
  });

  group('HomeSnapshotCache', () {
    test('round-trips a snapshot with its last synced time', () async {
      final cache = HomeSnapshotCache(prefs, 'user-a');
      expect(cache.load(), isNull);
      final synced = DateTime(2026, 10, 4, 14, 14);
      await cache.save(HomeFixtures.healthy(), synced);
      final back = cache.load()!;
      expect(back.lastSynced, synced);
      expect(back.score.composite, 82);
      expect(back.overdue.single.name, 'Clean gutters & downspouts');
      expect(back.setupSteps, HomeFixtures.healthy().setupSteps);
      expect(back.upcoming.first.dueDate, DateTime(2026, 10, 4));
    });

    test('round-trips every state fixture', () async {
      final cache = HomeSnapshotCache(prefs, 'user-a');
      for (final s in HomeFixtures.all().values) {
        await cache.save(s, DateTime(2026, 1, 1));
        expect(cache.load()!.firstName, s.firstName);
        expect(cache.load()!.away, s.away);
      }
    });

    test('is per user', () async {
      await HomeSnapshotCache(
        prefs,
        'user-a',
      ).save(HomeFixtures.healthy(), today);
      expect(HomeSnapshotCache(prefs, 'user-b').load(), isNull);
    });
  });

  test('sign-out wipes the queue and the cache of that user only', () async {
    final a = HomeLocalStore(prefs, 'user-a');
    final b = HomeLocalStore(prefs, 'user-b');
    await a.queue.enqueue('t1', today);
    await a.cache.save(HomeFixtures.healthy(), today);
    await b.queue.enqueue('t2', today);
    await HomeLocalStore.clearFor(prefs, 'user-a');
    expect(a.queue.all(), isEmpty);
    expect(a.cache.load(), isNull);
    expect(b.queue.pendingTaskIds, {'t2'});
  });
}
