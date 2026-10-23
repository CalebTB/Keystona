import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/features/emergency/models/emergency_contact.dart';
import 'package:keystona/features/emergency/providers/emergency_repository_provider.dart';
import 'package:keystona/features/emergency/providers/online_status_provider.dart';
import 'package:keystona/features/emergency/providers/phone_contact_picker_provider.dart';
import 'package:keystona/features/emergency/services/phone_contact_picker.dart';
import 'package:keystona/services/providers/service_providers.dart';

import '../../../support/fake_emergency_repository.dart';
import '../../../support/responsive_harness.dart';

/// Online status fixed for a test.
class FixedOnline extends OnlineStatus {
  FixedOnline(this.value);
  final bool value;
  @override
  bool build() => value;
}

/// A picker that returns a canned result.
class FakePhonePicker implements PhoneContactPicker {
  FakePhonePicker(this.result);
  final PhonePickResult result;
  @override
  Future<PhonePickResult> pick() async => result;
}

/// Repository whose contact fetch waits for [gate] (to hold the skeleton).
class SlowContactsRepository extends FakeEmergencyRepository {
  final gate = Completer<void>();
  @override
  Future<List<EmergencyContact>> fetchContacts() async {
    await gate.future;
    return super.fetchContacts();
  }
}

EmergencyContact contact(
  String id, {
  String name = 'Rob Jenkins',
  String? company = 'J&R Plumbing',
  String category = 'plumber',
  String phone = '(256) 555-0186',
  bool pinned = false,
  bool is24x7 = false,
  String? hours,
  String? notes,
  String? email,
  String? after,
}) => EmergencyContact(
  id: id,
  propertyId: FakeEmergencyRepository.fakePropertyId,
  userId: FakeEmergencyRepository.fakeUserId,
  name: name,
  companyName: company,
  category: category,
  phonePrimary: phone,
  phoneSecondary: after,
  email: email,
  availableHours: hours,
  notes: notes,
  is24x7: is24x7,
  isFavorite: pinned,
  createdAt: DateTime(2026, 1, 1),
  updatedAt: DateTime(2026, 1, 1),
);

/// Six contacts, two pinned.
List<EmergencyContact> sampleContacts() => [
  contact('jr', pinned: true, is24x7: true),
  contact(
    're',
    name: 'Ann',
    company: 'Ridgeline Electric',
    category: 'electrician',
    pinned: true,
    hours: 'Mon-Fri 7-5',
  ),
  contact('sh', name: 'Summit Heating', company: null, category: 'hvac_tech'),
  contact('mt', name: 'Mike', company: 'Mikes Tile', category: 'general_contractor'),
  contact('sm', name: 'Claims', company: 'Statewide Mutual', category: 'insurance_agent'),
  contact('nb', name: 'Dana next door', company: null, category: 'neighbor'),
];

Widget Function(Widget) contactsScope({
  required EmergencyRepositoryOverride repo,
  bool online = true,
  bool premium = false,
  PhoneContactPicker? picker,
}) => (child) => ProviderScope(
  overrides: [
    emergencyRepositoryProvider.overrideWithValue(repo),
    onlineStatusProvider.overrideWith(() => FixedOnline(online)),
    isPremiumProvider.overrideWithValue(premium),
    if (picker != null) phoneContactPickerProvider.overrideWithValue(picker),
  ],
  child: child,
);

typedef EmergencyRepositoryOverride = FakeEmergencyRepository;

/// [testResponsive] that waits for providers to load before checking for
/// layout errors (the stock one checks after a single frame, which is still
/// the skeleton).
void testContactsResponsive(
  String description,
  Widget Function() build, {
  required Widget Function(Widget) wrap,
}) {
  for (final viewport in activeViewports) {
    for (final scale in scalesFor(viewport)) {
      testWidgets('$description @ ${viewport.name}, text x$scale', (tester) async {
        await pumpScreen(
          tester,
          build,
          viewport: viewport,
          textScale: scale,
          wrap: wrap,
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  }
}
