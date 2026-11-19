import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/features/settings/providers/account_repository_provider.dart';
import 'package:keystona/features/settings/providers/pending_deletion_guard.dart';

import '../../support/fake_settings_repositories.dart';

void main() {
  ProviderContainer containerWith(FakeAccountRepository repo) {
    final container = ProviderContainer(
      overrides: [accountRepositoryProvider.overrideWithValue(repo)],
    );
    addTearDown(container.dispose);
    // The app keeps the notifier alive through the session hooks.
    container.listen(pendingDeletionGuardProvider, (_, _) {});
    return container;
  }

  test('signing in during the window restores the account once', () async {
    final repo = FakeAccountRepository()..cancelRestores = true;
    final container = containerWith(repo);
    final guard = container.read(pendingDeletionGuardProvider.notifier);

    await guard.onSignedIn('uid-1');
    await guard.onSignedIn('uid-1');

    expect(repo.cancelDeletionCalls, 1);
    expect(
      container.read(pendingDeletionGuardProvider),
      PendingDeletionNotice.restored,
    );
    guard.acknowledge();
    expect(
      container.read(pendingDeletionGuardProvider),
      PendingDeletionNotice.none,
    );
  });

  test('an account that was not pending shows nothing', () async {
    final repo = FakeAccountRepository();
    final container = containerWith(repo);
    await container.read(pendingDeletionGuardProvider.notifier).onSignedIn('u');
    expect(
      container.read(pendingDeletionGuardProvider),
      PendingDeletionNotice.none,
    );
  });

  test('a failed check is retried on the next sign-in', () async {
    final repo = FakeAccountRepository()..failWith = StateError('offline');
    final container = containerWith(repo);
    final guard = container.read(pendingDeletionGuardProvider.notifier);
    await guard.onSignedIn('uid-1');
    repo
      ..failWith = null
      ..cancelRestores = true;
    await guard.onSignedIn('uid-1');
    expect(
      container.read(pendingDeletionGuardProvider),
      PendingDeletionNotice.restored,
    );
  });

  test('sign-out clears the notice and the memo', () async {
    final repo = FakeAccountRepository()..cancelRestores = true;
    final container = containerWith(repo);
    final guard = container.read(pendingDeletionGuardProvider.notifier);
    await guard.onSignedIn('uid-1');
    guard.onSignedOut();
    expect(
      container.read(pendingDeletionGuardProvider),
      PendingDeletionNotice.none,
    );
    await guard.onSignedIn('uid-1');
    expect(repo.cancelDeletionCalls, 2);
  });
}
