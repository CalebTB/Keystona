import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/features/emergency/cache/emergency_cache_store.dart';
import 'package:keystona/features/emergency/cache/emergency_database.dart';

import '../support/insurance_fixtures.dart';

void main() {
  late EmergencyDatabase db;
  late EmergencyCacheStore store;

  setUp(() {
    db = EmergencyDatabase(NativeDatabase.memory());
    store = EmergencyCacheStore(db);
  });

  tearDown(() => db.close());

  test('insurance round-trips through the cache', () async {
    await store.replaceInsurance([policy(wind: 1)]);
    final back = (await store.insurance()).single;
    expect(back.windDeductiblePct, 1);
    expect(back.expirationDate, policy().expirationDate);
  });

  test('soft-deleted rows are not returned', () async {
    await store.replaceInsurance([policy(deletedAt: kNow)]);
    expect(await store.insurance(), isEmpty);
  });

  test('another user never sees the previous user\'s cache', () async {
    await store.ensureOwner('user-1');
    await store.replaceInsurance([policy()]);
    await store.setLastSyncedAt(kNow);

    await store.ensureOwner('user-2');

    expect(await store.insurance(), isEmpty);
    expect(await store.lastSyncedAt(), isNull);
  });

  test('the same user keeps the cache across restarts', () async {
    await store.ensureOwner('user-1');
    await store.replaceInsurance([policy()]);
    await store.ensureOwner('user-1');
    expect(await store.insurance(), hasLength(1));
  });

  test('signing out empties the cache', () async {
    await store.ensureOwner('user-1');
    await store.replaceInsurance([policy()]);
    await store.ensureOwner(null);
    expect(await store.insurance(), isEmpty);
  });

  test('the synced stamp persists', () async {
    await store.setLastSyncedAt(DateTime.utc(2026, 10, 5, 12));
    expect(await store.lastSyncedAt(), DateTime.utc(2026, 10, 5, 12));
  });
}
