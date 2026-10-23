import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/features/emergency/cache/cached_emergency_repository.dart';
import 'package:keystona/features/emergency/cache/emergency_bundle.dart';
import 'package:keystona/features/emergency/cache/emergency_cache_store.dart';
import 'package:keystona/features/emergency/cache/emergency_database.dart';
import 'package:keystona/features/emergency/cache/emergency_sync_service.dart';
import 'package:keystona/features/emergency/cache/offline_write_exception.dart';
import 'package:keystona/features/emergency/models/shutoff_photo.dart';
import 'package:keystona/features/emergency/repositories/emergency_repository.dart';

import '../../../support/fake_emergency_repository.dart';
import '../support/insurance_fixtures.dart';

void main() {
  late EmergencyDatabase db;
  late EmergencyCacheStore store;
  late FakeEmergencyRepository remote;
  late FakeConnectivity net;
  late MemoryPhotoFiles files;
  late FakeSyncSource source;
  late CachedEmergencyRepository repo;

  setUp(() {
    db = EmergencyDatabase(NativeDatabase.memory());
    store = EmergencyCacheStore(db);
    remote = FakeEmergencyRepository(policies: [policy()]);
    net = FakeConnectivity();
    files = MemoryPhotoFiles();
    // Background syncs must not overwrite what a test is checking.
    source = FakeSyncSource(EmergencyBundle(syncedAt: DateTime.utc(2026, 10, 5)))
      ..fail = true;
    final sync = EmergencySyncService(
      source: source,
      store: store,
      files: files,
      connectivity: net,
    );
    repo = CachedEmergencyRepository(
      remote: remote,
      store: store,
      files: files,
      sync: sync,
      connectivity: net,
    );
  });

  tearDown(() => db.close());

  group('reads', () {
    test('online read fills the cache and stamps the sync time', () async {
      expect(await repo.lastSyncedAt(), isNull);
      final fetched = await repo.fetchInsurance();
      expect(fetched.single.id, 'p1');
      expect(await repo.lastSyncedAt(), isNotNull);
      expect((await store.insurance()).single.carrier, 'Statewide Mutual');
    });

    test('offline read answers from the cache', () async {
      await repo.fetchInsurance();
      net.set(false);
      remote.failWith = Exception('must not be called');
      final cached = await repo.fetchInsurance();
      expect(cached.single.id, 'p1');
    });

    test('a failing network falls back to the cache', () async {
      await repo.fetchInsurance();
      remote.failWith = Exception('server down');
      expect((await repo.fetchInsurance()).single.id, 'p1');
    });

    test('a failing network with an empty cache rethrows', () async {
      remote.failWith = Exception('server down');
      expect(repo.fetchInsurance(), throwsException);
    });

    test('offline and never synced has nothing to show', () async {
      net.set(false);
      expect(
        repo.fetchInsurance(),
        throwsA(isA<EmergencyCacheEmptyException>()),
      );
    });

    test('no property stays "no property" online', () async {
      remote.hasProperty = false;
      expect(repo.fetchHub(), throwsA(isA<NoEmergencyPropertyException>()));
    });

    test('hub renders offline from the cache with the synced stamp', () async {
      await repo.fetchHub();
      net.set(false);
      final hub = await repo.fetchHub();
      expect(hub.policies.single.id, 'p1');
      expect(hub.propertyId, FakeEmergencyRepository.fakePropertyId);
      expect(hub.lastSyncedAt, isNotNull);
    });
  });

  group('writes', () {
    test('offline writes throw and never reach the server', () async {
      net.set(false);
      expect(
        repo.addInsurance({'policy_type': 'flood', 'carrier': 'Acme'}),
        throwsA(isA<OfflineWriteException>()),
      );
      expect(remote.policies.length, 1);
    });

    test('an online write is mirrored into the cache', () async {
      await repo.fetchInsurance();
      await repo.addInsurance({'policy_type': 'flood', 'carrier': 'Acme'});
      net.set(false);
      final offline = await repo.fetchInsurance();
      expect(offline.map((p) => p.carrier), contains('Acme'));
    });

    test('soft delete removes the row from the cache', () async {
      await repo.fetchInsurance();
      await repo.softDeleteInsurance('p1');
      net.set(false);
      expect(await repo.fetchInsurance(), isEmpty);
    });

    test('a write triggers a forced sync', () async {
      await repo.addInsurance({'policy_type': 'flood', 'carrier': 'Acme'});
      await Future<void>.delayed(Duration.zero);
      expect(source.calls, 1);
    });
  });

  group('photos', () {
    final photo = ShutoffPhoto(
      id: 'ph1',
      shutoffId: 's1',
      userId: 'user-1',
      filePath: 'user-1/s1/a.jpg',
      createdAt: DateTime.utc(2026, 10, 5),
    );

    test('offline URLs point at the saved file, keyed by file path', () async {
      await files.save(photo.filePath, Uint8List(2));
      net.set(false);
      final urls = await repo.signPhotoUrls([photo]);
      expect(urls['ph1'], Uri.file('/photos/${photo.filePath}').toString());
    });

    test('a photo without a saved file has no offline URL', () async {
      net.set(false);
      expect(await repo.signPhotoUrls([photo]), isEmpty);
    });
  });

  group('sync service', () {
    test('a bundle replaces the cache and downloads photos', () async {
      source.fail = false;
      source.bundle = EmergencyBundle(
        syncedAt: DateTime.utc(2026, 10, 6),
        propertyId: 'property-1',
        address: '1428 Elm Hollow',
        insurance: [policy(id: 'p9')],
        photos: [
          ShutoffPhoto(
            id: 'ph1',
            shutoffId: 's1',
            userId: 'user-1',
            filePath: 'user-1/s1/a.jpg',
            createdAt: DateTime.utc(2026, 10, 5),
          ),
        ],
        photoUrlsByPath: const {'user-1/s1/a.jpg': 'https://example.test/a'},
      );
      final sync = EmergencySyncService(
        source: source,
        store: store,
        files: files,
        connectivity: net,
      );
      expect(await sync.sync(force: true), isTrue);
      expect((await store.insurance()).single.id, 'p9');
      expect((await store.property())?.address, '1428 Elm Hollow');
      expect(files.saved.keys, ['user-1/s1/a.jpg']);
      expect(await store.lastSyncedAt(), DateTime.utc(2026, 10, 6));
    });

    test('a failed sync leaves the cache alone', () async {
      await repo.fetchInsurance();
      source.fail = true;
      final sync = EmergencySyncService(
        source: source,
        store: store,
        files: files,
        connectivity: net,
      );
      expect(await sync.sync(force: true), isFalse);
      expect((await store.insurance()).single.id, 'p1');
    });

    test('reads are throttled, forced syncs are not', () async {
      final sync = EmergencySyncService(
        source: source,
        store: store,
        files: files,
        connectivity: net,
      );
      await sync.sync();
      await sync.sync();
      expect(source.calls, 1);
      await sync.sync(force: true);
      expect(source.calls, 2);
    });
  });
}
