import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/widgets/error_view.dart';
import 'package:keystona/features/emergency/contacts_copy.dart';
import 'package:keystona/features/emergency/screens/contacts_list_screen.dart';
import 'package:keystona/features/emergency/widgets/contact_call_button.dart';
import 'package:keystona/features/emergency/widgets/contacts_empty_state.dart';
import 'package:keystona/features/emergency/widgets/contacts_list_skeleton.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../support/fake_emergency_repository.dart';
import '../../../support/responsive_harness.dart';
import 'contacts_harness.dart';

FakeEmergencyRepository _repo([int? count]) {
  final list = sampleContacts();
  if (count != null) {
    while (list.length < count) {
      list.add(contact('x${list.length}', name: 'Extra ${list.length}', company: null));
    }
  }
  return FakeEmergencyRepository(contacts: list);
}

Future<void> _open(
  WidgetTester tester,
  FakeEmergencyRepository repo, {
  bool online = true,
  bool premium = false,
}) async {
  await pumpScreen(
    tester,
    () => const ContactsListScreen(),
    viewport: kViewports[1],
    wrap: contactsScope(repo: repo, online: online, premium: premium),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testContactsResponsive(
    'contacts list',
    () => const ContactsListScreen(),
    wrap: contactsScope(repo: _repo()),
  );

  testWidgets('shows both sections and the usage meter on Free', (t) async {
    await _open(t, _repo());
    expect(find.text(ContactsCopy.pinnedHeader), findsOneWidget);
    expect(find.text(ContactsCopy.restHeader), findsOneWidget);
    expect(find.text('J&R Plumbing'), findsOneWidget);
    expect(find.text('6 of 10 contacts on Free'), findsOneWidget);
  });

  testWidgets('premium hides the usage meter', (t) async {
    await _open(t, _repo(), premium: true);
    expect(find.textContaining('contacts on Free'), findsNothing);
  });

  testWidgets('positions: names left, call buttons and Add at the right', (t) async {
    await _open(t, _repo());
    final screen = t.getSize(find.byType(ContactsListScreen));
    final call = t.getRect(find.byType(ContactCallButton).first);
    expect(call.right, greaterThanOrEqualTo(screen.width - 24));
    final name = t.getTopLeft(find.text('J&R Plumbing'));
    expect(name.dx, lessThan(screen.width / 3));
    final add = t.getRect(find.text(ContactsCopy.add));
    expect(add.right, greaterThan(screen.width - 40));
    expect(t.getTopLeft(find.text(ContactsCopy.backToEmergency)).dx,
        lessThan(screen.width / 3));
  });

  testWidgets('loading shows the skeleton', (t) async {
    final repo = SlowContactsRepository();
    await pumpScreen(
      t,
      () => const ContactsListScreen(),
      viewport: kViewports[1],
      wrap: contactsScope(repo: repo),
    );
    await t.pump();
    expect(find.byType(ContactsListSkeleton), findsOneWidget);
    repo.gate.complete();
    await t.pumpAndSettle();
    expect(find.byType(ContactsListSkeleton), findsNothing);
  });

  testWidgets('error shows retry, which reloads', (t) async {
    final repo = _repo()..failWith = Exception('boom');
    await _open(t, repo);
    expect(find.byType(ErrorView), findsOneWidget);
    repo.failWith = null;
    await t.tap(find.text('Try again'));
    await t.pumpAndSettle();
    expect(find.text('J&R Plumbing'), findsOneWidget);
  });

  testWidgets('no contacts shows the empty state', (t) async {
    await _open(t, FakeEmergencyRepository());
    expect(find.byType(ContactsEmptyState), findsOneWidget);
  });

  testWidgets('search with no match offers Add someone', (t) async {
    await _open(t, _repo());
    await t.enterText(find.byType(TextField), 'zzzz');
    await t.pump(const Duration(milliseconds: 400));
    expect(find.textContaining('No one matches.'), findsOneWidget);
    expect(find.text(ContactsCopy.noMatchAction), findsOneWidget);
  });

  testWidgets('offline: Add shows the connection snackbar', (t) async {
    await _open(t, _repo(), online: false);
    await t.tap(find.text(ContactsCopy.add));
    await t.pump();
    expect(find.text(ContactsCopy.needsConnection), findsOneWidget);
    expect(find.text(ContactsCopy.addTitle), findsNothing);
  });

  testWidgets('free limit: the 11th contact opens the upgrade sheet', (t) async {
    await _open(t, _repo(10));
    await t.tap(find.text(ContactsCopy.add));
    await t.pumpAndSettle();
    expect(find.text(ContactsCopy.limitSheet.headline), findsOneWidget);
    expect(find.text(ContactsCopy.addTitle), findsNothing);
  });

  testWidgets('under the limit Add opens the sheet', (t) async {
    await _open(t, _repo());
    await t.tap(find.text(ContactsCopy.add));
    await t.pumpAndSettle();
    expect(find.text(ContactsCopy.addTitle), findsOneWidget);
  });
}
