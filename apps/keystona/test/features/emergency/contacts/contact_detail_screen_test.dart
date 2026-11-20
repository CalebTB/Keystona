import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:keystona/core/router/app_router.dart';
import 'package:keystona/core/widgets/error_view.dart';
import 'package:keystona/features/emergency/contacts_copy.dart';
import 'package:keystona/features/emergency/screens/contact_detail_screen.dart';
import 'package:keystona/features/emergency/widgets/contact_detail_skeleton.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../support/fake_emergency_repository.dart';
import '../../../support/responsive_harness.dart';
import 'contacts_harness.dart';

FakeEmergencyRepository _repo({bool threePinned = false}) {
  final list = [
    contact(
      'jr',
      pinned: true,
      is24x7: true,
      after: '(256) 555-0199',
      email: 'office@jr.co',
      hours: 'Office M-F 7-5',
      notes: 'Ask for Rob.',
    ),
    contact('b', name: 'Dana', company: null, category: 'neighbor'),
    if (threePinned) ...[
      contact('p1', name: 'P1', company: null, pinned: true),
      contact('p2', name: 'P2', company: null, pinned: true),
    ],
  ];
  return FakeEmergencyRepository(contacts: list);
}

Future<void> _open(
  WidgetTester tester,
  FakeEmergencyRepository repo,
  String id, {
  bool online = true,
}) async {
  await pumpScreen(
    tester,
    () => ContactDetailScreen(contactId: id),
    viewport: kViewports[1],
    wrap: contactsScope(repo: repo, online: online),
  );
  await tester.pumpAndSettle();
}

const _contactsListMarker = 'contacts list route';

/// Like [_open], inside a GoRouter (the screen leaves through the router).
Future<void> _openInRouter(
  WidgetTester tester,
  FakeEmergencyRepository repo,
  String id,
) async {
  tester.view.physicalSize = kViewports[1].size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => ContactDetailScreen(contactId: id),
      ),
      GoRoute(
        path: AppRoutes.emergencyContacts,
        builder: (_, _) => const Text(_contactsListMarker),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    contactsScope(repo: repo)(MaterialApp.router(routerConfig: router)),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testContactsResponsive(
    'contact detail',
    () => const ContactDetailScreen(contactId: 'jr'),
    wrap: contactsScope(repo: _repo()),
  );

  testWidgets('shows numbers and notes; hides sections without data', (t) async {
    await _open(t, _repo(), 'jr');
    expect(find.text('J&R Plumbing'), findsOneWidget);
    expect(find.text(ContactsCopy.numbers), findsOneWidget);
    expect(find.text('(256) 555-0199'), findsOneWidget);
    expect(find.text(ContactsCopy.notes), findsOneWidget);

    await _open(t, _repo(), 'b');
    expect(find.text(ContactsCopy.notes), findsNothing);
    expect(find.text(ContactsCopy.afterHours), findsNothing);
  });

  testWidgets('positions: Edit at the right, back at the left, rows split', (t) async {
    await _open(t, _repo(), 'jr');
    final w = t.getSize(find.byType(ContactDetailScreen)).width;
    expect(t.getRect(find.text(ContactsCopy.edit)).right, greaterThan(w - 40));
    expect(t.getTopLeft(find.text(ContactsCopy.backToContacts)).dx, lessThan(w / 3));
    expect(t.getRect(find.text('(256) 555-0199')).right, greaterThan(w - 40));
    expect(t.getTopLeft(find.text(ContactsCopy.afterHours)).dx, lessThan(w / 3));
    final call = t.getRect(find.text(ContactsCopy.call));
    final text = t.getRect(find.text(ContactsCopy.text));
    final pin = t.getRect(find.text(ContactsCopy.pinned));
    expect(call.center.dx, lessThan(text.center.dx));
    expect(text.center.dx, lessThan(pin.center.dx));
  });

  testWidgets('loading shows the skeleton', (t) async {
    final slow = SlowContactsRepository();
    await pumpScreen(
      t,
      () => const ContactDetailScreen(contactId: 'jr'),
      viewport: kViewports[1],
      wrap: contactsScope(repo: slow),
    );
    await t.pump();
    expect(find.byType(ContactDetailSkeleton), findsOneWidget);
    // Let the held fetch finish so no skeleton animation outlives the test.
    slow.gate.complete();
    await t.pumpAndSettle();
  });

  testWidgets('error shows retry', (t) async {
    final bad = _repo()..failWith = Exception('boom');
    await _open(t, bad, 'jr');
    expect(find.byType(ErrorView), findsOneWidget);
  });

  testWidgets('unknown id shows not found', (t) async {
    await _open(t, _repo(), 'nope');
    expect(find.text(ContactsCopy.notFoundTitle), findsOneWidget);
  });

  testWidgets('pin toggles through the repository', (t) async {
    final repo = _repo();
    await _open(t, repo, 'b');
    await t.tap(find.text(ContactsCopy.pin));
    await t.pumpAndSettle();
    expect(repo.contacts.firstWhere((c) => c.id == 'b').isFavorite, isTrue);
  });

  testWidgets('free pin limit opens the upgrade sheet and does not pin', (t) async {
    final repo = _repo(threePinned: true);
    await _open(t, repo, 'b');
    await t.tap(find.text(ContactsCopy.pin));
    await t.pumpAndSettle();
    expect(find.text(ContactsCopy.pinSheet.headline), findsOneWidget);
    expect(repo.contacts.firstWhere((c) => c.id == 'b').isFavorite, isFalse);
  });

  testWidgets('offline: pin and remove show the snackbar and write nothing', (t) async {
    final repo = _repo();
    await _open(t, repo, 'b', online: false);
    await t.tap(find.text(ContactsCopy.pin));
    await t.pump();
    expect(find.text(ContactsCopy.needsConnection), findsOneWidget);
    expect(repo.contacts.firstWhere((c) => c.id == 'b').isFavorite, isFalse);
    await t.ensureVisible(find.text(ContactsCopy.remove));
    await t.tap(find.text(ContactsCopy.remove));
    await t.pump();
    expect(repo.contacts.any((c) => c.id == 'b'), isTrue);
  });

  testWidgets('remove asks first, then hard-deletes with no Undo', (t) async {
    final repo = _repo();
    await _openInRouter(t, repo, 'b');
    await t.ensureVisible(find.text(ContactsCopy.remove));
    await t.tap(find.text(ContactsCopy.remove));
    await t.pumpAndSettle();
    expect(find.text(ContactsCopy.confirmTitle), findsOneWidget);
    await t.tap(find.text(ContactsCopy.confirmAction));
    await t.pumpAndSettle();
    expect(repo.contacts.any((c) => c.id == 'b'), isFalse);
    expect(find.text('Undo'), findsNothing);
    // With nothing to pop, the screen falls back to the contacts list.
    expect(find.text(_contactsListMarker), findsOneWidget);
  });

  testWidgets('a contact on a project is kept and the reason is shown', (
    t,
  ) async {
    final repo = _repo()..inUseContactIds.add('b');
    await _open(t, repo, 'b');
    await t.ensureVisible(find.text(ContactsCopy.remove));
    await t.tap(find.text(ContactsCopy.remove));
    await t.pumpAndSettle();
    await t.tap(find.text(ContactsCopy.confirmAction));
    await t.pumpAndSettle();
    expect(repo.contacts.any((c) => c.id == 'b'), isTrue);
    expect(find.text(ContactsCopy.removeInUse), findsOneWidget);
  });

  testWidgets('cancelling the confirm keeps the contact', (t) async {
    final repo = _repo();
    await _open(t, repo, 'b');
    await t.ensureVisible(find.text(ContactsCopy.remove));
    await t.tap(find.text(ContactsCopy.remove));
    await t.pumpAndSettle();
    await t.tap(find.text('Cancel'));
    await t.pumpAndSettle();
    expect(repo.contacts.any((c) => c.id == 'b'), isTrue);
  });
}
