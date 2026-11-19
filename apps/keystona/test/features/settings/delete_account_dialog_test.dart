import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/widgets/aurora/aurora_button.dart';
import 'package:keystona/features/settings/providers/account_repository_provider.dart';
import 'package:keystona/features/settings/widgets/delete/delete_account_dialog.dart';
import 'package:keystona/features/settings/widgets/delete/pending_deletion_restored_listener.dart';
import 'package:keystona/features/settings/providers/pending_deletion_guard.dart';
import 'package:keystona/features/settings/widgets/delete/show_delete_account_dialog.dart';
import 'package:keystona/services/providers/service_providers.dart';

import '../../support/fake_settings_repositories.dart';
import '../../support/responsive_harness.dart';

const _delete = 'Delete my account';

void main() {
  late FakeAccountRepository repo;

  setUp(() => repo = FakeAccountRepository());

  List<Override> overrides({bool premium = false}) => [
    accountRepositoryProvider.overrideWithValue(repo),
    isPremiumProvider.overrideWithValue(premium),
  ];

  /// A page with a button that opens the dialog, as the Hub does.
  Future<void> open(WidgetTester tester, {bool premium = false}) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: overrides(premium: premium),
        child: MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => showDeleteAccountDialog(context),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  PrimaryButton deleteButton(WidgetTester tester) =>
      tester.widget<PrimaryButton>(find.widgetWithText(PrimaryButton, _delete));

  testWidgets('shows the counts from the kit, in words', (tester) async {
    await open(tester);
    expect(find.text('Delete your account?'), findsOneWidget);
    expect(
      find.textContaining('12 documents, 34 completed tasks, 2 projects'),
      findsOneWidget,
    );
    expect(find.textContaining('30 days to change your mind.'), findsOneWidget);
    expect(find.text('Save a copy of your record first →'), findsOneWidget);
    expect(find.text('TYPE DELETE TO CONFIRM'), findsOneWidget);
  });

  testWidgets('the button waits for DELETE (any case, trimmed)', (
    tester,
  ) async {
    await open(tester);
    expect(deleteButton(tester).onPressed, isNull);

    await tester.enterText(find.byType(TextField), 'delet');
    await tester.pump();
    expect(deleteButton(tester).onPressed, isNull);

    await tester.enterText(find.byType(TextField), ' delete ');
    await tester.pump();
    expect(deleteButton(tester).onPressed, isNotNull);

    // Tapping while disabled never reaches the repository.
    await tester.enterText(find.byType(TextField), '');
    await tester.pump();
    await tester.tap(find.text(_delete));
    await tester.pump();
    expect(repo.requestDeletionCalls, 0);
  });

  testWidgets('success: deletion requested, signed out everywhere, closed', (
    tester,
  ) async {
    await open(tester);
    await tester.enterText(find.byType(TextField), 'DELETE');
    await tester.pump();
    await tester.tap(find.text(_delete));
    await tester.pumpAndSettle();

    expect(repo.requestDeletionCalls, 1);
    expect(repo.signOutEverywhereCalls, 1);
    expect(find.text('Delete your account?'), findsNothing);
  });

  testWidgets('failure: a snackbar, the dialog stays, nothing signs out', (
    tester,
  ) async {
    await open(tester);
    repo.failWith = Exception('down');
    await tester.enterText(find.byType(TextField), 'DELETE');
    await tester.pump();
    await tester.tap(find.text(_delete));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('We couldn’t delete your account'),
      findsOneWidget,
    );
    expect(find.text('Delete your account?'), findsOneWidget);
    expect(repo.signOutEverywhereCalls, 0);
    expect(deleteButton(tester).onPressed, isNotNull);
  });

  testWidgets('Keep my account closes without a request', (tester) async {
    await open(tester);
    await tester.tap(find.text('Keep my account'));
    await tester.pumpAndSettle();
    expect(find.text('Delete your account?'), findsNothing);
    expect(repo.requestDeletionCalls, 0);
  });

  testWidgets('subscribers are told to cancel billing in the store', (
    tester,
  ) async {
    await open(tester);
    expect(
      find.textContaining('doesn’t cancel your subscription'),
      findsNothing,
    );
    await tester.tap(find.text('Keep my account'));
    await tester.pumpAndSettle();

    await open(tester, premium: true);
    expect(
      find.textContaining('doesn’t cancel your subscription'),
      findsOneWidget,
    );
  });

  testWidgets('positions: stacked full-width buttons, 44 pt, delete first', (
    tester,
  ) async {
    await open(tester);
    final dialog = tester.getRect(find.byType(Dialog));
    final del = tester.getRect(find.widgetWithText(PrimaryButton, _delete));
    final keep = tester.getRect(
      find.widgetWithText(SecondaryButton, 'Keep my account'),
    );
    expect(del.height, greaterThanOrEqualTo(44));
    expect(keep.height, greaterThanOrEqualTo(44));
    expect(del.bottom, lessThan(keep.top));
    expect(del.width, closeTo(keep.width, 1));
    expect(del.left, greaterThan(dialog.left));
    expect(del.right, lessThan(dialog.right));
    // The warning ring and title sit at the left.
    expect(
      tester.getRect(find.text('Delete your account?')).left,
      closeTo(del.left, 1),
    );
  });

  testWidgets('restored listener shows one snackbar, then acknowledges', (
    tester,
  ) async {
    repo.cancelRestores = true;
    late ProviderContainer container;
    await tester.pumpWidget(
      ProviderScope(
        overrides: overrides(),
        child: MaterialApp(
          home: Consumer(
            builder: (context, ref, _) {
              container = ProviderScope.containerOf(context);
              return const Scaffold(
                body: PendingDeletionRestoredListener(child: SizedBox()),
              );
            },
          ),
        ),
      ),
    );
    await container
        .read(pendingDeletionGuardProvider.notifier)
        .onSignedIn('uid-1');
    await tester.pumpAndSettle();

    expect(
      find.text('Welcome back — your account is restored.'),
      findsOneWidget,
    );
    expect(
      container.read(pendingDeletionGuardProvider),
      PendingDeletionNotice.none,
    );
  });

  testResponsive(
    'delete dialog has no overflow',
    () => const DeleteAccountDialog(),
    wrap: (app) => ProviderScope(
      overrides: [
        accountRepositoryProvider.overrideWithValue(FakeAccountRepository()),
        isPremiumProvider.overrideWithValue(true),
      ],
      child: app,
    ),
  );
}
