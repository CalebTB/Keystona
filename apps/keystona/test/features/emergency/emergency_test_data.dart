import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/providers/provider_retry.dart';
import 'package:keystona/core/theme/aurora_sizes.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:keystona/features/emergency/models/emergency_contact.dart';
import 'package:keystona/features/emergency/models/emergency_hub_overview.dart';
import 'package:keystona/features/emergency/models/shutoff_detail.dart';
import 'package:keystona/features/emergency/models/insurance_policy.dart';
import 'package:keystona/features/emergency/models/shutoff_local.dart';
import 'package:keystona/features/emergency/models/utility_shutoff.dart';
import 'package:keystona/features/emergency/providers/emergency_repository_provider.dart';
import 'package:keystona/features/home_profile/models/property_brief.dart';
import 'package:keystona/features/home_profile/providers/systems_provider.dart';
import 'package:keystona/services/providers/service_providers.dart';

import '../../support/fake_emergency_repository.dart';
import '../../support/responsive_harness.dart';

final _stamp = DateTime(2026, 10, 1).toIso8601String();

/// A shutoff row; [extra] overrides any column.
UtilityShutoff shutoff(
  String type, {
  bool complete = true,
  Map<String, dynamic> extra = const {},
}) => UtilityShutoff.fromJson({
  'id': 'shutoff-$type',
  'property_id': FakeEmergencyRepository.fakePropertyId,
  'user_id': FakeEmergencyRepository.fakeUserId,
  'utility_type': type,
  'location_description': switch (type) {
    'water' => 'Basement, on the pipe left of the water heater',
    'gas' => 'Outside on the left side of the house, by the meter',
    _ => 'Garage, on the wall next to the side door',
  },
  'is_complete': complete,
  'valve_type': type == 'electrical' ? null : 'ball',
  'turn_direction': type == 'electrical' ? null : 'clockwise',
  'tools_required': <String>[],
  'created_at': _stamp,
  'updated_at': _stamp,
  ...extra,
});

/// 18 breakers, 1 to 18, Kitchen for the first six.
List<Map<String, dynamic>> breakerJson() => [
  for (var i = 1; i <= 18; i++)
    {
      'number': '$i',
      'label': i <= 6 ? 'Kitchen $i' : 'Other $i',
      'amps': 20,
      'area': i <= 6 ? 'Kitchen' : 'Rooms',
    },
];

EmergencyContact contact(
  String id,
  String name,
  String category, {
  bool pinned = true,
  bool is24x7 = false,
  String? hours,
}) => EmergencyContact.fromJson({
  'id': id,
  'property_id': FakeEmergencyRepository.fakePropertyId,
  'user_id': FakeEmergencyRepository.fakeUserId,
  'name': name,
  'category': category,
  'phone_primary': '(256) 555-0186',
  'is_24x7': is24x7,
  'is_favorite': pinned,
  'available_hours': hours,
  'created_at': _stamp,
  'updated_at': _stamp,
});

InsurancePolicy policy({String? claims = '(256) 555-0100'}) =>
    InsurancePolicy.fromJson({
      'id': 'policy-1',
      'property_id': FakeEmergencyRepository.fakePropertyId,
      'user_id': FakeEmergencyRepository.fakeUserId,
      'policy_type': 'homeowners',
      'carrier': 'Statewide Mutual',
      'policy_number': 'HO-4471-882',
      'claims_phone': claims,
      'created_at': _stamp,
      'updated_at': _stamp,
    });

ShutoffLocal local(String id, String label) => ShutoffLocal(
  id: id,
  shutoffId: 'shutoff-water',
  propertyId: FakeEmergencyRepository.fakePropertyId,
  userId: FakeEmergencyRepository.fakeUserId,
  label: label,
  locationDescription: 'Behind the toilet, low on the wall',
  handleType: 'oval',
  turnDirection: 'clockwise',
  createdAt: DateTime(2026, 10, 1),
  updatedAt: DateTime(2026, 10, 1),
);

/// A repository with everything set up: water and electrical ready, gas not.
FakeEmergencyRepository populatedRepo() => FakeEmergencyRepository(
  shutoffs: [
    shutoff('water'),
    shutoff(
      'electrical',
      extra: {
        'main_breaker_amperage': 200,
        'circuit_directory': breakerJson(),
        'company_phone': '(256) 555-0170',
      },
    ),
    shutoff('gas', complete: false),
  ],
  locals: [local('l1', 'Upstairs bathroom'), local('l2', 'Kitchen sink')],
  contacts: [
    contact('c1', 'J&R Plumbing', 'plumber', is24x7: true),
    contact('c2', 'Ridgeline Electric', 'electrician', hours: 'Mon–Fri 7–5'),
  ],
  policies: [policy()],
  synced: DateTime.now().subtract(const Duration(minutes: 4)),
);

/// Provider overrides every Emergency screen test needs: the fake repository,
/// a property brief (no Supabase) and connectivity.
List<Override> emergencyOverrides(
  FakeEmergencyRepository repo, {
  bool online = true,
}) => [
  emergencyRepositoryProvider.overrideWithValue(repo),
  propertyBriefProvider.overrideWith(
    (ref) async =>
        const PropertyBrief(id: 'property-1', addressLine1: '1428 Elm Hollow'),
  ),
  isOnlineProvider.overrideWith((ref) => Stream.value(online)),
];

Widget Function(Widget) scoped(List<Override> overrides) =>
    (app) => ProviderScope(
      retry: noAutomaticRetry,
      overrides: overrides,
      child: _OnlineWatcher(child: app),
    );

/// Keeps [isOnlineProvider] listened to, as the app's offline banner does, so
/// a `ref.read` in a handler sees the connectivity value, not "still loading".
class _OnlineWatcher extends ConsumerWidget {
  const _OnlineWatcher({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(isOnlineProvider);
    return child;
  }
}

/// Registers one test per curated viewport and text scale. The screen is
/// pumped until the fake repository's futures have resolved, then [check]
/// asserts positions. A fresh repository is made for every case.
void testLoaded(
  String description,
  Widget Function() build,
  FakeEmergencyRepository Function() repo, {
  bool online = true,
  Future<void> Function(WidgetTester tester, TestViewport viewport)? check,
}) {
  for (final viewport in activeViewports) {
    for (final scale in scalesFor(viewport)) {
      testWidgets('$description @ ${viewport.name}, text x$scale', (
        tester,
      ) async {
        await pumpScreen(
          tester,
          build,
          viewport: viewport,
          textScale: scale,
          wrap: scoped(emergencyOverrides(repo(), online: online)),
        );
        await tester.pump();
        await tester.pump();
        expect(tester.takeException(), isNull);
        if (check != null) await check(tester, viewport);
        expect(tester.takeException(), isNull);
      });
    }
  }
}

/// Width the page content gets: the screen, capped at the content max width.
double contentWidth(TestViewport viewport) =>
    viewport.size.width < AuroraSizes.contentMaxWidth
    ? viewport.size.width
    : AuroraSizes.contentMaxWidth;

/// A repository whose reads never finish: the screens stay on their skeleton.
class HangingRepository extends FakeEmergencyRepository {
  @override
  Future<EmergencyHubOverview> fetchHub() =>
      Completer<EmergencyHubOverview>().future;

  @override
  Future<ShutoffDetail?> fetchShutoffDetail(String utilityType) =>
      Completer<ShutoffDetail?>().future;
}
