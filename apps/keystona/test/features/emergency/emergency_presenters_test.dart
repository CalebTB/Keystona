import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/features/emergency/hub_copy.dart';
import 'package:keystona/features/emergency/models/breaker_entry.dart';
import 'package:keystona/features/emergency/models/emergency_hub_overview.dart';
import 'package:keystona/features/emergency/presenters/breaker_filter.dart';
import 'package:keystona/features/emergency/presenters/hub_readiness.dart';
import 'package:keystona/features/emergency/presenters/hub_rows.dart';
import 'package:keystona/features/emergency/presenters/hub_sync_label.dart';
import 'package:keystona/features/emergency/presenters/shutoff_calls.dart';
import 'package:keystona/features/emergency/presenters/shutoff_detail_rows.dart';
import 'package:keystona/features/emergency/presenters/shutoff_form_values.dart';
import 'package:keystona/features/emergency/presenters/shutoff_steps.dart';
import 'package:keystona/features/emergency/presenters/shutoff_summary.dart';

import 'emergency_test_data.dart';

EmergencyHubOverview overview({
  List<String> ready = const [],
  int contacts = 0,
  bool withPolicy = false,
}) =>
    EmergencyHubOverview(
      shutoffs: [for (final t in ready) shutoff(t)],
      favoriteContacts: const [],
      totalContactCount: contacts,
      policies: withPolicy ? [policy()] : const [],
    );

void main() {
  group('HubReadiness', () {
    test('counts the five items and names the next one', () {
      final r = HubReadiness.of(
        overview(ready: ['water', 'electrical'], contacts: 1),
      );
      expect(r.ready, 3);
      expect(r.shutoffsReady, 2);
      expect(r.next, HubNextStep.gas);
      expect(r.isEmpty, isFalse);
    });

    test('nothing set up is the Empty screen; a started shutoff is not', () {
      expect(HubReadiness.of(overview()).isEmpty, isTrue);
      expect(HubReadiness.of(overview()).next, HubNextStep.water);
      final started = EmergencyHubOverview(
        shutoffs: [shutoff('gas', complete: false)],
        favoriteContacts: const [],
        totalContactCount: 0,
        policies: const [],
      );
      expect(HubReadiness.of(started).isEmpty, isFalse);
    });

    test('all five ready has no next step', () {
      final r = HubReadiness.of(
        overview(
          ready: ['water', 'gas', 'electrical'],
          contacts: 2,
          withPolicy: true,
        ),
      );
      expect(r.ready, HubReadiness.total);
      expect(r.next, isNull);
    });
  });

  test('HubSyncLabel reads MIN, HR and DAY AGO', () {
    final now = DateTime(2026, 10, 23, 12);
    String? at(Duration d) => HubSyncLabel.of(now.subtract(d), now: now);
    expect(HubSyncLabel.of(null, now: now), isNull);
    expect(at(const Duration(seconds: 20)), 'JUST NOW');
    expect(at(const Duration(minutes: 4)), '4 MIN AGO');
    expect(at(const Duration(hours: 3)), '3 HR AGO');
    expect(at(const Duration(days: 1)), '1 DAY AGO');
    expect(at(const Duration(days: 5)), '5 DAYS AGO');
  });

  group('ShutoffSteps', () {
    test('saved steps win over generated ones', () {
      final s = shutoff('water', extra: {'steps': ['Do this.']});
      expect(ShutoffSteps.forShutoff(s), ['Do this.']);
    });

    test('generated from tools, valve and turn', () {
      final s = shutoff('gas', extra: {
        'tools_required': ['12-inch wrench'],
        'valve_type': 'lever',
      });
      final steps = ShutoffSteps.forShutoff(s);
      expect(steps.first, 'Grab 12-inch wrench.');
      expect(steps[1], 'Find the lever.');
      expect(steps[2], contains('**a quarter turn clockwise**'));
    });

    test('electrical defaults carry the main amps', () {
      final s = shutoff('electrical', extra: {'main_breaker_amperage': 200});
      expect(ShutoffSteps.forShutoff(s)[1], contains('**MAIN 200**'));
    });

    test('spans split bold runs', () {
      final spans = ShutoffSteps.spans('Turn **now** please');
      expect(spans.map((s) => (s.text, s.bold)), [
        ('Turn ', false),
        ('now', true),
        (' please', false),
      ]);
    });
  });

  test('ShutoffSummary joins valve, turn and local count', () {
    expect(
      ShutoffSummary.line(shutoff('water'), localCount: 3),
      'BALL VALVE · TURN CLOCKWISE · +3 LOCAL',
    );
    final panel = shutoff('electrical', extra: {
      'main_breaker_amperage': 200,
      'circuit_directory': breakerJson(),
    });
    expect(ShutoffSummary.line(panel), 'MAIN 200 A · 18 BREAKERS');
  });

  test('ShutoffDetailRows says "None needed" and adds the quarter turn', () {
    final rows = ShutoffDetailRows.build(shutoff('water'));
    expect(rows.firstWhere((r) => r.label == 'TOOLS').value, 'None needed');
    expect(
      rows.firstWhere((r) => r.label == 'TURN').value,
      'Clockwise · ¼ turn',
    );
  });

  group('ShutoffCalls', () {
    final contacts = [
      contact('c1', 'J&R Plumbing', 'plumber', is24x7: true),
      contact('c2', 'Ridgeline Electric', 'electrician', hours: 'Mon–Fri 7–5'),
      contact('c3', 'Other Plumber', 'plumber', pinned: false),
    ];

    test('water dials the pinned plumber', () {
      final calls = ShutoffCalls.build(shutoff('water'), contacts);
      expect(calls.single.title, 'Call J&R Plumbing');
      expect(calls.single.meta, 'YOUR PINNED PLUMBER · 24/7');
    });

    test('no pinned contact for the category hides the card', () {
      expect(ShutoffCalls.build(shutoff('water'), const []), isEmpty);
    });

    test('electrical has the electrician and the power company', () {
      final s = shutoff('electrical', extra: {'company_phone': '(256) 555-0170'});
      final calls = ShutoffCalls.build(s, contacts);
      expect(calls.map((c) => c.title), [
        'Call Ridgeline Electric',
        'Call the power company',
      ]);
    });

    test('gas uses the company phone and no contact', () {
      final s = shutoff('gas', extra: {
        'company_name': 'Valley Natural Gas',
        'company_phone': '(256) 555-0144',
      });
      final calls = ShutoffCalls.build(s, contacts);
      expect(calls.single.title, 'Call Valley Natural Gas');
      expect(ShutoffCalls.build(shutoff('gas'), contacts), isEmpty);
    });
  });

  group('ShutoffFormValues', () {
    test('Save needs WHERE IS IT', () {
      const empty = ShutoffFormValues(type: 'gas');
      expect(empty.isValid, isFalse);
      expect(const ShutoffFormValues(type: 'gas', where: ' Meter ').isValid, isTrue);
    });

    test('a typed phone needs enough digits; bad amps block Save', () {
      expect(
        const ShutoffFormValues(type: 'gas', where: 'x', companyPhone: '12')
            .isValid,
        isFalse,
      );
      expect(
        const ShutoffFormValues(type: 'electrical', where: 'x', mainAmps: 'abc')
            .isValid,
        isFalse,
      );
    });

    test('water writes valve fields and no company or breakers', () {
      final map = const ShutoffFormValues(
        type: 'water',
        where: 'Basement',
        tools: 'wrench, pegboard',
      ).toMap();
      expect(map['valve_type'], 'lever');
      expect(map['tools_required'], ['wrench', 'pegboard']);
      expect(map.containsKey('company_phone'), isFalse);
      expect(map.containsKey('circuit_directory'), isFalse);
    });

    test('electrical writes the breaker map and drops blank numbers', () {
      final map = ShutoffFormValues(
        type: 'electrical',
        where: 'Garage',
        mainAmps: '200',
        breakers: const [
          BreakerEntry(number: '1', label: 'Range', amps: 50, area: 'Kitchen'),
          BreakerEntry(number: ' '),
        ],
      ).toMap();
      expect(map['main_breaker_amperage'], 200);
      expect((map['circuit_directory'] as List).length, 1);
      expect(map.containsKey('valve_type'), isFalse);
    });

    test('round-trips an existing shutoff', () {
      final s = shutoff('gas', extra: {'company_phone': '(256) 555-0144'});
      final values = ShutoffFormValues.from('gas', s);
      expect(values.where, s.locationDescription);
      expect(values.companyPhone, '(256) 555-0144');
    });
  });

  test('BreakerFilter counts matches for an area', () {
    final breakers = [
      for (final j in breakerJson()) BreakerEntry.fromJson(j),
    ];
    expect(BreakerFilter(breakers).shown, 18);
    expect(BreakerFilter(breakers, area: 'Kitchen').shown, 6);
    expect(BreakerFilter(breakers, area: 'Water').shown, 0);
  });

  test('HubRows builds initials and the contact meta line', () {
    expect(HubRows.initials('J&R Plumbing'), 'JP');
    expect(
      HubRows.contactMeta(contact('c', 'Ridgeline', 'electrician', hours: 'Mon–Fri 7–5')),
      'ELECTRICIAN · MON–FRI 7–5',
    );
    expect(
      HubRows.contactMeta(contact('c', 'J&R', 'plumber', is24x7: true)),
      'PLUMBER · (256) 555-0186',
    );
    expect(HubRows.insuranceMeta(policy()), 'POLICY HO-4471-882 · CLAIMS LINE');
    expect(HubCopy.shutoffsLabel(2, 3), 'SHUTOFFS · 2 OF 3 READY');
  });
}
