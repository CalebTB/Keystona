import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/features/subscription/services/revenuecat_identity.dart';

import '../../support/fake_settings_repositories.dart';

void main() {
  late FakePurchasesGateway gateway;
  late RevenueCatIdentity identity;

  setUp(() {
    gateway = FakePurchasesGateway();
    identity = RevenueCatIdentity(gateway, configured: () => true);
  });

  test('sign-in logs in with the Supabase uid', () async {
    await identity.syncUser('uid-1');
    expect(gateway.calls, ['logIn:uid-1']);
    expect(identity.currentUserId, 'uid-1');
  });

  test('a repeat event for the same user does not log in again', () async {
    await identity.syncUser('uid-1');
    await identity.syncUser('uid-1');
    expect(gateway.calls, ['logIn:uid-1']);
  });

  test('a different user logs in as the new uid', () async {
    await identity.syncUser('uid-1');
    await identity.syncUser('uid-2');
    expect(gateway.calls, ['logIn:uid-1', 'logIn:uid-2']);
  });

  test('sign-out logs out a known user', () async {
    await identity.syncUser('uid-1');
    await identity.logOut();
    expect(gateway.calls, ['logIn:uid-1', 'logOut']);
    expect(identity.currentUserId, isNull);
  });

  test('syncUser(null) logs out', () async {
    await identity.syncUser('uid-1');
    await identity.syncUser(null);
    expect(gateway.calls.last, 'logOut');
  });

  test('log-out on an anonymous user is skipped, not thrown', () async {
    await identity.logOut();
    expect(gateway.calls, isEmpty);
  });

  test('a throwing log-out is swallowed', () async {
    gateway
      ..anonymous = false
      ..failLogOutWhenAnonymous = true;
    // isAnonymous false -> logOut runs, then succeeds; force a throw instead.
    final throwing = _ThrowingGateway();
    final id = RevenueCatIdentity(throwing, configured: () => true);
    await id.logOut();
    expect(throwing.attempted, isTrue);
  });

  test('a failed log-in is swallowed and retried on the next event', () async {
    gateway.failLogInWith = StateError('offline');
    await identity.syncUser('uid-1');
    expect(identity.currentUserId, isNull);
    gateway.failLogInWith = null;
    await identity.syncUser('uid-1');
    expect(identity.currentUserId, 'uid-1');
  });

  test('nothing is called while RevenueCat is not configured', () async {
    final off = RevenueCatIdentity(gateway, configured: () => false);
    await off.syncUser('uid-1');
    await off.logOut();
    await off.syncUser(null);
    expect(gateway.calls, isEmpty);
  });
}

class _ThrowingGateway implements PurchasesGateway {
  bool attempted = false;

  @override
  Future<bool> isAnonymous() async => false;

  @override
  Future<void> logIn(String appUserId) async {}

  @override
  Future<void> logOut() async {
    attempted = true;
    throw StateError('sdk failure');
  }
}
