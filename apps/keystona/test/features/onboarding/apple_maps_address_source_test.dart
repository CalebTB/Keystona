import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/features/onboarding/models/onboarding_models.dart';
import 'package:keystona/features/onboarding/services/apple_maps_address_source.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const source = AppleMapsAddressSource();
  final calls = <MethodCall>[];

  void answer(Object? Function(MethodCall call) reply) {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(AppleMapsAddressSource.channel, (call) async {
          calls.add(call);
          return reply(call);
        });
  }

  tearDown(() {
    calls.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(AppleMapsAddressSource.channel, null);
  });

  group('suggest', () {
    test('maps Apple Maps rows to two-line suggestions', () async {
      answer(
        (_) => [
          {'title': '184 Stark St', 'subtitle': 'Austin, TX, United States'},
          {'title': '184 Stanton Ave', 'subtitle': 'Dallas, TX, United States'},
        ],
      );
      final found = await source.suggest('184 Sta');
      expect(calls.single.arguments, {'query': '184 Sta'});
      expect(found.map((a) => a.street), ['184 Stark St', '184 Stanton Ave']);
      expect(found.first.detail, 'Austin, TX, United States');
      expect(found.first.zip, isEmpty);
    });

    test('too short: no call', () async {
      answer((_) => const []);
      expect(await source.suggest('18'), isEmpty);
      expect(calls, isEmpty);
    });

    test('nothing from Apple Maps falls back to the typed format', () async {
      answer((_) => const []);
      final found = await source.suggest('1 Main St, Austin, TX 78704');
      expect(found.single.zip, '78704');
      expect(found.single.detail, isNull);
    });

    test('a failed search falls back to the typed format, no error', () async {
      answer((_) => throw PlatformException(code: 'search_failed'));
      expect(await source.suggest('184 Sta'), isEmpty);
      final typed = await source.suggest('1 Main St, Austin, TX 78704');
      expect(typed.single.zip, '78704');
    });

    test('a build without the native side falls back too', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(AppleMapsAddressSource.channel, null);
      expect(await source.suggest('184 Sta'), isEmpty);
    });
  });

  group('resolve', () {
    const picked = OnbAddress(
      street: '184 Stark St',
      city: '',
      state: '',
      zip: '',
      detail: 'Austin, TX, United States',
    );

    test('fills street, city, state and a 5-digit ZIP', () async {
      answer(
        (_) => {
          'street': '184 Stark St',
          'city': 'Austin',
          'state': 'tx',
          'zip': '78704-1234',
          'country': 'US',
        },
      );
      final address = await source.resolve(picked);
      expect(calls.single.arguments, {
        'title': '184 Stark St',
        'subtitle': 'Austin, TX, United States',
      });
      expect(address!.street, '184 Stark St');
      expect(address.city, 'Austin');
      expect(address.state, 'TX');
      expect(address.zip, '78704');
      expect(address.detail, isNull);
    });

    test('incomplete or not found: null', () async {
      answer(
        (_) => {
          'street': '184 Stark St',
          'city': 'Austin',
          'state': '',
          'zip': '',
        },
      );
      expect(await source.resolve(picked), isNull);
      answer((_) => null);
      expect(await source.resolve(picked), isNull);
    });

    test('an already complete address needs no call', () async {
      answer((_) => throw StateError('should not be called'));
      const typed = OnbAddress(
        street: '1 Main St',
        city: 'Austin',
        state: 'TX',
        zip: '78704',
      );
      expect(await source.resolve(typed), same(typed));
      expect(calls, isEmpty);
    });
  });
}
