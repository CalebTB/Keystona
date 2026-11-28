import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/motion/emergency_motion_scope.dart';
import 'package:keystona/core/theme/aurora_motion.dart';
import 'package:keystona/core/widgets/aurora/aurora_shake.dart';
import 'package:keystona/features/subscription/models/free_limits.dart';
import 'package:keystona/core/widgets/aurora/aurora_button.dart';
import 'package:keystona/core/widgets/aurora/aurora_toggle_row.dart';
import 'package:keystona/features/emergency/contacts_copy.dart';
import 'package:keystona/features/emergency/services/phone_contact_picker.dart';
import 'package:keystona/features/emergency/widgets/contact_form_sheet.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../support/fake_emergency_repository.dart';
import '../../../support/motion_harness.dart';
import '../../../support/responsive_harness.dart';
import '../../../support/shake_probe.dart';
import 'contacts_harness.dart';

Widget _form({void Function(String?)? onClose}) =>
    Scaffold(body: ContactFormSheet(asSheet: false, onClose: onClose ?? (_) {}));

bool _saveEnabled(WidgetTester t) =>
    t.widget<SaveButton>(find.byType(SaveButton)).onPressed != null;

Future<void> _open(
  WidgetTester t,
  FakeEmergencyRepository repo, {
  Widget? form,
  bool online = true,
  bool premium = false,
  PhoneContactPicker? picker,
}) async {
  await pumpScreen(
    t,
    () => form ?? _form(),
    viewport: kViewports[1],
    wrap: contactsScope(
      repo: repo,
      online: online,
      premium: premium,
      picker: picker,
    ),
  );
  await t.pumpAndSettle();
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testContactsResponsive(
    'add contact form',
    _form,
    wrap: contactsScope(repo: FakeEmergencyRepository()),
  );

  testWidgets('Save with a missing name or a short phone saves nothing, '
      'shows help and shakes the first bad field', (t) async {
    final repo = FakeEmergencyRepository();
    final haptics = recordHaptics();
    await _open(t, repo);
    expect(_saveEnabled(t), isTrue);
    await t.tap(find.byType(SaveButton));
    await t.pump();
    await t.pump(const Duration(milliseconds: 50));
    expect(repo.contacts, isEmpty);
    expect(find.text(ContactsCopy.nameMissing.toUpperCase()), findsOneWidget);
    expect(find.text(ContactsCopy.phoneMissing.toUpperCase()), findsOneWidget);
    // The name is first: only it moves.
    expect(shakeOffset(t, index: 0), isNot(0));
    expect(shakeOffset(t, index: 1), 0);
    expect(haptics.played, isNotEmpty);
    await t.pumpAndSettle();

    await t.enterText(find.widgetWithText(TextField, ContactsCopy.nameHint), 'Dana');
    await t.enterText(find.widgetWithText(TextField, ContactsCopy.phoneHint), '256555');
    await t.pump();
    expect(find.text(ContactsCopy.phoneNeeds(6)), findsWidgets);
    await t.tap(find.byType(SaveButton));
    await t.pump();
    await t.pump(const Duration(milliseconds: 50));
    expect(repo.contacts, isEmpty);
    expect(shakeOffset(t, index: 1), isNot(0));
    await t.pumpAndSettle();

    await t.enterText(find.widgetWithText(TextField, ContactsCopy.phoneHint), '2565550100');
    await t.pump();
    expect(find.text(ContactsCopy.phoneGood), findsOneWidget);
  });

  testWidgets('inside Emergency the same Save shows help but never moves '
      'or buzzes', (t) async {
    final repo = FakeEmergencyRepository();
    final haptics = recordHaptics();
    await _open(
      t,
      repo,
      form: EmergencyMotionScope(child: _form()),
    );
    await t.tap(find.byType(SaveButton));
    await t.pump();
    await t.pump(const Duration(milliseconds: 50));
    expect(find.text(ContactsCopy.nameMissing.toUpperCase()), findsOneWidget);
    expect(anyShaking(t), isFalse);
    expect(find.byType(AuroraShake), findsWidgets);
    expect(haptics.played, isEmpty);
    expect(repo.contacts, isEmpty);
  });

  testWidgets('inside Emergency, Save on an invalid form jumps to the bad '
      'field: the offset is final after one pump', (t) async {
    await _open(
      t,
      FakeEmergencyRepository(),
      form: EmergencyMotionScope(child: _form()),
    );
    final scrollable = t.state<ScrollableState>(
      find
          .descendant(
            of: find.byType(SingleChildScrollView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    // Name is the first bad field; scroll it out of view first.
    scrollable.position.jumpTo(scrollable.position.maxScrollExtent);
    await t.pump();
    expect(scrollable.position.pixels, greaterThan(0));
    final before = scrollable.position.pixels;
    await t.tap(find.byType(SaveButton));
    await t.pump();
    final landed = scrollable.position.pixels;
    expect(landed, lessThan(before));
    // Final: another 300 ms moves nothing (an eased scroll would still travel).
    await t.pump(const Duration(milliseconds: 300));
    expect(scrollable.position.pixels, landed);
  });

  group('sheet', () {
    // A phone with a notch / Dynamic Island: 62 pt of status bar.
    const topInset = 62.0;

    Future<List<String?>> openSheet(WidgetTester t, {bool emergency = true}) async {
      final results = <String?>[];
      t.view.physicalSize = kViewports[1].size;
      t.view.devicePixelRatio = 1.0;
      addTearDown(t.view.reset);
      await t.pumpWidget(
        contactsScope(repo: FakeEmergencyRepository())(
          MaterialApp(
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(padding: const EdgeInsets.only(top: topInset)),
              child: child!,
            ),
            home: Builder(
              builder: (context) {
                // A nested navigator stands in for the tab shell.
                final page = Navigator(
                  onGenerateRoute: (_) => MaterialPageRoute<void>(
                    builder: (inner) => Scaffold(
                      body: Center(
                        child: TextButton(
                          onPressed: () => showAddContactSheet(inner).then(
                            results.add,
                          ),
                          child: const Text('open'),
                        ),
                      ),
                    ),
                  ),
                );
                return emergency ? EmergencyMotionScope(child: page) : page;
              },
            ),
          ),
        ),
      );
      await t.tap(find.text('open'));
      await t.pump();
      return results;
    }

    testWidgets('header sits below the status bar, above the tab shell', (
      t,
    ) async {
      await openSheet(t);
      expect(
        t.getTopLeft(find.text(ContactsCopy.cancel)).dy,
        greaterThanOrEqualTo(topInset),
      );
      expect(
        t.getTopLeft(find.text(ContactsCopy.save)).dy,
        greaterThanOrEqualTo(topInset),
      );
      // Root navigator only: a sheet on the tab's navigator has two.
      expect(
        find.ancestor(
          of: find.byType(ContactFormSheet),
          matching: find.byType(Navigator),
        ),
        findsOneWidget,
      );
    });

    testWidgets('Cancel closes the sheet and returns null', (t) async {
      final results = await openSheet(t);
      await t.tap(find.text(ContactsCopy.cancel));
      await t.pump();
      expect(find.byType(ContactFormSheet), findsNothing);
      expect(results, [null]);
    });

    testWidgets('Save on an empty form shows the outline and help', (t) async {
      final results = await openSheet(t);
      await t.tap(find.byType(SaveButton));
      await t.pump();
      expect(find.text(ContactsCopy.nameMissing.toUpperCase()), findsOneWidget);
      expect(find.byType(ContactFormSheet), findsOneWidget);
      expect(results, isEmpty);
    });
  });

  testWidgets('positions: Cancel at the left, Save at the right', (t) async {
    await _open(t, FakeEmergencyRepository());
    final w = t.getSize(find.byType(ContactFormSheet)).width;
    expect(t.getTopLeft(find.text(ContactsCopy.cancel)).dx, lessThan(w / 4));
    expect(t.getRect(find.text(ContactsCopy.save)).right, greaterThan(w - 40));
  });

  testWidgets('saving a person + company stores company_name and name', (t) async {
    final repo = FakeEmergencyRepository();
    String? closedWith;
    await _open(t, repo, form: _form(onClose: (id) => closedWith = id));
    await t.enterText(find.widgetWithText(TextField, ContactsCopy.nameHint), 'Ridgeline Electric');
    await t.enterText(find.widgetWithText(TextField, ContactsCopy.optional).first, 'Ann');
    await t.enterText(find.widgetWithText(TextField, ContactsCopy.phoneHint), '2565550100');
    await t.pump();
    await t.tap(find.text(ContactsCopy.save));
    // Not pumpAndSettle: the test's onClose leaves the form on screen, still
    // showing its saving state (an endless spinner).
    await t.pump();
    // onClose runs after "Saved" has played (B8).
    await t.pump(AuroraMotion.saveHold + const Duration(milliseconds: 100));
    final saved = repo.contacts.single;
    expect(saved.companyName, 'Ridgeline Electric');
    expect(saved.name, 'Ann');
    expect(closedWith, saved.id);
  });

  testWidgets('offline Save shows the snackbar and writes nothing', (t) async {
    final repo = FakeEmergencyRepository();
    await _open(t, repo, online: false);
    await t.enterText(find.widgetWithText(TextField, ContactsCopy.nameHint), 'Dana');
    await t.enterText(find.widgetWithText(TextField, ContactsCopy.phoneHint), '2565550100');
    await t.pump();
    await t.tap(find.text(ContactsCopy.save));
    await t.pump();
    expect(find.text(ContactsCopy.needsConnection), findsOneWidget);
    expect(repo.contacts, isEmpty);
  });

  testWidgets('a save failure keeps the form and shows the error', (t) async {
    final repo = FakeEmergencyRepository();
    await _open(t, repo);
    await t.enterText(find.widgetWithText(TextField, ContactsCopy.nameHint), 'Dana');
    await t.enterText(find.widgetWithText(TextField, ContactsCopy.phoneHint), '2565550100');
    await t.pump();
    repo.failWith = Exception('boom');
    await t.tap(find.text(ContactsCopy.save));
    await t.pumpAndSettle();
    expect(find.text(ContactsCopy.saveFailed), findsOneWidget);
    expect(_saveEnabled(t), isTrue);
  });

  testWidgets('server cap (KL001) on save opens the same upgrade sheet', (t) async {
    final repo = FakeEmergencyRepository();
    await _open(t, repo);
    await t.enterText(find.widgetWithText(TextField, ContactsCopy.nameHint), 'Dana');
    await t.enterText(find.widgetWithText(TextField, ContactsCopy.phoneHint), '2565550100');
    await t.pump();
    // The client count says there is room; the server trigger disagrees.
    repo.failWith = const ContactLimitReachedException(FreeLimits.contacts);
    await t.tap(find.text(ContactsCopy.save));
    await t.pumpAndSettle();
    expect(find.text(ContactsCopy.limitSheet.headline), findsOneWidget);
    expect(find.text(ContactsCopy.saveFailed), findsNothing);
    expect(_saveEnabled(t), isTrue);
  });

  testWidgets('free limit: saving the 11th contact opens the upgrade sheet', (t) async {
    final repo = FakeEmergencyRepository(
      contacts: [for (var i = 0; i < 10; i++) contact('c$i', name: 'C$i', company: null)],
    );
    await _open(t, repo);
    await t.enterText(find.widgetWithText(TextField, ContactsCopy.nameHint), 'Dana');
    await t.enterText(find.widgetWithText(TextField, ContactsCopy.phoneHint), '2565550100');
    await t.pump();
    await t.tap(find.text(ContactsCopy.save));
    await t.pumpAndSettle();
    expect(find.text(ContactsCopy.limitSheet.headline), findsOneWidget);
    expect(repo.contacts.length, 10);
  });

  testWidgets('free pin limit: the pin switch stays off at 3 pinned', (t) async {
    final repo = FakeEmergencyRepository(
      contacts: [
        for (var i = 0; i < 3; i++)
          contact('c$i', name: 'C$i', company: null, pinned: true),
      ],
    );
    await _open(t, repo);
    final pinSwitch = find.byWidgetPredicate(
      (w) => w is AuroraSwitch && w.semanticLabel == ContactsCopy.pinToggle,
    );
    await t.ensureVisible(pinSwitch);
    await t.pump();
    await t.tap(pinSwitch);
    await t.pumpAndSettle();
    expect(find.text(ContactsCopy.pinSheet.headline), findsOneWidget);
  });

  testWidgets('edit prefills NAME with the company and PERSON with the name', (t) async {
    final c = contact('a');
    await _open(
      t,
      FakeEmergencyRepository(contacts: [c]),
      form: Scaffold(
        body: ContactFormSheet(asSheet: false, existing: c, onClose: (_) {}),
      ),
    );
    expect(find.text(ContactsCopy.editTitle), findsOneWidget);
    expect(find.widgetWithText(TextField, 'J&R Plumbing'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Rob Jenkins'), findsOneWidget);
  });

  testWidgets('picking from the phone fills the fields', (t) async {
    await _open(
      t,
      FakeEmergencyRepository(),
      picker: FakePhonePicker(
        const PhonePicked(displayName: 'Dana', phone: '2565550100', email: 'd@x.co'),
      ),
    );
    await t.tap(find.text(ContactsCopy.pickFromPhone));
    await t.pumpAndSettle();
    expect(find.widgetWithText(TextField, 'Dana'), findsOneWidget);
    expect(find.widgetWithText(TextField, '2565550100'), findsOneWidget);
    expect(_saveEnabled(t), isTrue);
  });

  testWidgets('permission denied shows the explanation', (t) async {
    await _open(
      t,
      FakeEmergencyRepository(),
      picker: FakePhonePicker(const PhonePickDenied()),
    );
    await t.tap(find.text(ContactsCopy.pickFromPhone));
    await t.pump();
    expect(find.text(ContactsCopy.permissionDenied), findsOneWidget);
  });
}
