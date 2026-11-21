import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/theme/aurora_motion.dart';
import 'package:keystona/core/theme/aurora_sizes.dart';
import 'package:keystona/core/widgets/aurora/aurora_button.dart';
import 'package:keystona/features/settings/providers/settings_identity_provider.dart';
import 'package:keystona/features/settings/screens/settings_profile_screen.dart';

import '../../support/fake_settings_repositories.dart';
import '../../support/responsive_harness.dart';
import '../../support/settings_screen_harness.dart';
import '../../support/shake_probe.dart';
import 'package:keystona/features/settings/settings_copy.dart';

/// updateName waits on [gate] so a test can look at the optimistic state.
class _GatedAccountRepository extends FakeAccountRepository {
  final Completer<void> gate = Completer<void>();

  @override
  Future<void> updateName(String name) async {
    await gate.future;
    return super.updateName(name);
  }
}

Future<SettingsHarness> pumpProfile(
  WidgetTester tester, {
  SettingsHarness? harness,
  TestViewport? viewport,
}) async {
  final h = harness ?? SettingsHarness();
  await pumpScreen(
    tester,
    () => const SettingsProfileScreen(),
    viewport: viewport ?? kViewports[1],
    wrap: h.wrap,
  );
  return h;
}

ProviderContainer containerOf(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(SettingsProfileScreen)));

bool saveEnabled(WidgetTester tester) =>
    tester.widget<SaveButton>(find.byType(SaveButton)).onPressed != null;

void main() {
  testResponsive(
    'profile lays out',
    () => const SettingsProfileScreen(),
    wrap: SettingsHarness().wrap,
  );

  testWidgets('Save is top right and grey until the name changes', (
    tester,
  ) async {
    await pumpProfile(tester);
    final width = tester.view.physicalSize.width;
    final save = tester.getRect(find.byType(SaveButton));
    expect(width - save.right, lessThan(AuroraSizes.minTouch));
    expect(save.top, lessThan(tester.getTopLeft(find.text('Profile')).dy));
    expect(saveEnabled(tester), isFalse);

    await tester.enterText(find.byType(TextField).first, 'Caleb B');
    await tester.pump();
    expect(saveEnabled(tester), isTrue);

    // Emptying the name is a change that cannot be saved: Save stays tappable
    // and shakes the name (A6) instead of writing.
    final before = containerOf(tester).read(profileNameProvider);
    await tester.enterText(find.byType(TextField).first, '  ');
    await tester.pump();
    expect(saveEnabled(tester), isTrue);
    await tester.tap(find.byType(SaveButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text(SettingsHubCopy.nameMissing.toUpperCase()), findsOneWidget);
    expect(shakeOffset(tester), isNot(0));
    expect(containerOf(tester).read(profileNameProvider), before);
  });

  testWidgets('no Change photo, no Last changed; email is locked', (
    tester,
  ) async {
    await pumpProfile(tester);
    expect(find.text('Change photo'), findsNothing);
    expect(find.textContaining('Last changed'), findsNothing);
    expect(find.text('caleb@email.com'), findsOneWidget);
    expect(
      find.text('TIED TO YOUR SIGN-IN · CONTACT SUPPORT TO CHANGE IT'),
      findsOneWidget,
    );
    expect(find.text('C'), findsOneWidget);
  });

  testWidgets('password section only for email sign-ins', (tester) async {
    await pumpProfile(tester);
    expect(find.text('PASSWORD'), findsOneWidget);
    await pumpProfile(
      tester,
      harness: SettingsHarness(usesPassword: false),
    );
    await tester.pump();
    expect(find.text('PASSWORD'), findsNothing);
    expect(find.text('Change'), findsNothing);
  });

  testWidgets('a valid password change enables Save and is sent', (
    tester,
  ) async {
    final h = await pumpProfile(tester);
    await tester.tap(find.text('Change'));
    await tester.pump();
    expect(find.text('Cancel'), findsOneWidget);
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(1), 'old-pass');
    await tester.enterText(fields.at(2), 'new-pass-1');
    await tester.pump();
    expect(saveEnabled(tester), isTrue);
    await tester.tap(find.byType(SaveButton));
    await tester.pump();
    await tester.pump();
    expect(h.account.passwordChanges, [(current: 'old-pass', next: 'new-pass-1')]);
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('this device, and sign out of other devices', (tester) async {
    final h = await pumpProfile(tester);
    await tester.ensureVisible(find.text('Sign out of other devices'));
    expect(find.text('This device'), findsOneWidget);
    expect(find.text('THIS DEVICE'), findsOneWidget);
    final pill = tester.getTopRight(find.text('THIS DEVICE')).dx;
    expect(pill, greaterThan(tester.view.physicalSize.width / 2));
    final action = find.text('Sign out of other devices');
    await tester.tap(action);
    await tester.pump();
    await tester.pump();
    expect(h.account.signOutOthersCalls, 1);
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('name save is optimistic and succeeds', (tester) async {
    final repo = _GatedAccountRepository();
    await pumpProfile(tester, harness: SettingsHarness(account: repo));
    await tester.enterText(find.byType(TextField).first, 'Caleb B');
    await tester.pump();
    await tester.tap(find.byType(SaveButton));
    await tester.pump();
    expect(containerOf(tester).read(profileNameProvider), 'Caleb B');
    repo.gate.complete();
    await tester.pump();
    await tester.pump();
    await tester.pump(AuroraMotion.saveHold);
    expect(repo.names, ['Caleb B']);
    expect(containerOf(tester).read(profileNameProvider), 'Caleb B');
    expect(find.text('Profile saved'), findsOneWidget);
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('a failed name save rolls back and says so', (tester) async {
    final repo = _GatedAccountRepository();
    await pumpProfile(tester, harness: SettingsHarness(account: repo));
    await tester.enterText(find.byType(TextField).first, 'Caleb B');
    await tester.pump();
    await tester.tap(find.byType(SaveButton));
    await tester.pump();
    expect(containerOf(tester).read(profileNameProvider), 'Caleb B');
    repo.gate.completeError(Exception('offline'));
    await tester.pump();
    await tester.pump();
    expect(containerOf(tester).read(profileNameProvider), 'Caleb');
    expect(find.text("Couldn't save your profile."), findsOneWidget);
    await tester.pump(const Duration(seconds: 10));
  });
}
