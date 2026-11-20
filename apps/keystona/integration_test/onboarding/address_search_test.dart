// Device test: the real onboarding address screen with the real Apple Maps
// search (needs a network). Run on an iOS simulator or phone:
//   flutter test integration_test/onboarding/address_search_test.dart -d <id>
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:keystona/core/router/app_router.dart';
import 'package:keystona/features/onboarding/services/apple_maps_address_source.dart';

import '../../test/features/onboarding/onboarding_test_support.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('typing a street shows Apple Maps suggestions; a pick fills it', (
    tester,
  ) async {
    final h = OnbHarness(addressSource: const AppleMapsAddressSource());
    await pumpFlow(tester, h, initial: AppRoutes.onboardingProperty);
    await tester.enterText(find.byType(TextField).first, '1 Infinite Loop');

    // Wait (up to ~8 s) for real suggestions from Apple Maps.
    final suggestion = find.text('CUPERTINO, CA, UNITED STATES');
    for (var i = 0; i < 40 && suggestion.evaluate().isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(suggestion, findsWidgets);
    expect(find.textContaining('COULD NOT LOOK THAT UP'), findsNothing);

    await tester.tap(suggestion.first);
    final filled = find.text('CUPERTINO · 95014');
    for (var i = 0; i < 40 && filled.evaluate().isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(filled, findsOneWidget);
  });
}
