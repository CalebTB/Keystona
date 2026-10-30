import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/features/home/providers/home_local_store.dart';
import 'package:keystona/features/home/providers/home_offline_queue.dart';
import 'package:keystona/features/home/providers/home_session_provider.dart';
import 'package:keystona/features/home/providers/home_user_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/home_fixtures.dart';

/// Stands in for the signed-in user id.
final _testUser = StateProvider<String?>((_) => 'user-a');

void main() {
  late ProviderContainer container;
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    container = ProviderContainer(
      overrides: [
        homeUserIdProvider.overrideWith((ref) => ref.watch(_testUser)),
      ],
    );
    addTearDown(container.dispose);
    // Keep the provider alive like the app does.
    container.listen(homeSessionProvider, (_, _) {});
  });

  HomeSession read() => container.read(homeSessionProvider);
  HomeSessionNotifier notifier() =>
      container.read(homeSessionProvider.notifier);

  test('starts pristine', () {
    expect(read().hiddenBannerIds, isEmpty);
    expect(read().awayBaseline, isNull);
    expect(read().awaySeen, isFalse);
    expect(read().appOpenRecorded, isFalse);
  });

  test('hiding a banner lasts for the session', () {
    notifier().hideBanner('insurance');
    notifier().hideBanner('emergency');
    expect(read().hiddenBannerIds, {'insurance', 'emergency'});
  });

  test('keeps the first away list only', () {
    final r = HomeFixtures.returning();
    notifier().captureAway(r.lastAppOpen!, r.away);
    notifier().captureAway(DateTime(2027), const []);
    notifier().captureAway(DateTime(2027), r.away.take(1).toList());
    expect(read().awayBaseline!.lastOpen, r.lastAppOpen);
    expect(read().awayBaseline!.items, r.away);
  });

  test('an empty away list is not kept', () {
    notifier().captureAway(DateTime(2026, 10, 4), const []);
    expect(read().awayBaseline, isNull);
  });

  test('seen and recorded flags', () {
    notifier().markAwaySeen();
    notifier().markAppOpenRecorded();
    expect(read().awaySeen, isTrue);
    expect(read().appOpenRecorded, isTrue);
  });

  test('sign-out resets everything', () async {
    final r = HomeFixtures.returning();
    notifier().hideBanner('insurance');
    notifier().captureAway(r.lastAppOpen!, r.away);
    notifier().markAwaySeen();
    notifier().markAppOpenRecorded();

    container.read(_testUser.notifier).state = null;

    expect(read().hiddenBannerIds, isEmpty);
    expect(read().awayBaseline, isNull);
    expect(read().awaySeen, isFalse);
    expect(read().appOpenRecorded, isFalse);
  });

  test('another user does not inherit the session', () {
    notifier().hideBanner('insurance');
    container.read(_testUser.notifier).state = 'user-b';
    expect(read().hiddenBannerIds, isEmpty);
  });

  test('sign-out wipes that user\'s offline queue and cache', () async {
    final store = HomeLocalStore(prefs, 'user-a');
    await store.queue.enqueue('t1', DateTime(2026, 10, 4));
    await store.cache.save(HomeFixtures.healthy(), DateTime(2026, 10, 4));

    container.read(_testUser.notifier).state = null;
    read(); // rebuilds the session, which wipes the old user's data
    await Future<void>.delayed(const Duration(milliseconds: 20));

    expect(prefs.containsKey(HomeOfflineQueue.keyFor('user-a')), isFalse);
    expect(store.cache.load(), isNull);
  });
}
