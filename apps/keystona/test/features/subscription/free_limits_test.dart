import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/features/settings/models/plan_usage.dart';
import 'package:keystona/features/subscription/models/free_limits.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../support/settings_fixtures.dart';

void main() {
  group('FreeLimits constants', () {
    test('match the decided caps', () {
      expect(FreeLimits.documents, 25);
      expect(FreeLimits.projects, 2);
      expect(FreeLimits.contacts, 10);
      expect(FreeLimits.pins, 3);
      expect(FreeLimits.itemPhotos, 4);
    });
  });

  group('PlanUsage colours and words', () {
    test('below 80 percent is cobalt with the plain count', () {
      const usage = PlanUsage(used: 12, limit: 25);
      expect(usage.tone, UsageTone.cobalt);
      expect(usage.label, '12 OF 25');
      expect(usage.fraction, closeTo(0.48, 0.001));
    });

    test('80 percent and above is amber (8 of 10)', () {
      const usage = PlanUsage(used: 8, limit: 10);
      expect(usage.tone, UsageTone.amber);
      expect(usage.label, '8 OF 10');
      expect(usage.isAtLimit, isFalse);
    });

    test('just under 80 percent stays cobalt (7 of 10)', () {
      expect(const PlanUsage(used: 7, limit: 10).tone, UsageTone.cobalt);
    });

    test('at the limit is coral and says so in words', () {
      const usage = PlanUsage(used: 2, limit: 2);
      expect(usage.tone, UsageTone.coral);
      expect(usage.label, '2 OF 2 · AT LIMIT');
      expect(usage.fraction, 1);
    });

    test('over the limit is clamped to a full bar', () {
      const usage = PlanUsage(used: 30, limit: 25);
      expect(usage.fraction, 1);
      expect(usage.isAtLimit, isTrue);
    });

    test('premium-only has no tone and an empty bar', () {
      const usage = PlanUsage.premiumOnly();
      expect(usage.tone, UsageTone.none);
      expect(usage.label, 'PREMIUM ONLY');
      expect(usage.fraction, 0);
      expect(usage.isAtLimit, isFalse);
    });

    test('forPlan reads the kit fixture in drawing order', () {
      final rows = PlanUsage.forPlan(SettingsFixtures.free);
      expect(rows.map((u) => u.label), [
        '12 OF 25',
        '2 OF 2 · AT LIMIT',
        '8 OF 10',
        'PREMIUM ONLY',
      ]);
      expect(PlanUsage.anyAtLimit(SettingsFixtures.free), isTrue);
      expect(PlanUsage.anyAtLimit(SettingsFixtures.atLimit), isTrue);
    });
  });

  group('KL001 mapping', () {
    PostgrestException limit(String table, {String? detail}) =>
        PostgrestException(
          message: '${FreeLimits.messagePrefix}$table',
          code: 'KL001',
          details: detail,
        );

    test('documents becomes DocumentLimitException', () {
      expect(
        FreeLimits.fromServerError(limit('documents', detail: '25')),
        isA<DocumentLimitException>(),
      );
    });

    test('projects carries the server limit', () {
      final e = FreeLimits.fromServerError(limit('projects', detail: '2'));
      expect(e, isA<ProjectLimitReachedException>());
      expect((e as ProjectLimitReachedException).limit, 2);
    });

    test('emergency_contacts becomes the contact exception', () {
      final e = FreeLimits.fromServerError(
        limit('emergency_contacts', detail: '10'),
      );
      expect(e, isA<ContactLimitReachedException>());
      expect((e as ContactLimitReachedException).limit, 10);
    });

    test('missing detail falls back to the constant', () {
      final e = FreeLimits.fromServerError(limit('projects'));
      expect((e as ProjectLimitReachedException).limit, FreeLimits.projects);
    });

    test('other errors are not mapped', () {
      expect(
        FreeLimits.fromServerError(
          const PostgrestException(message: 'boom', code: '23505'),
        ),
        isNull,
      );
      expect(FreeLimits.fromServerError(StateError('x')), isNull);
    });

    test('mapServerLimit throws the typed exception and rethrows the rest',
        () async {
      await expectLater(
        FreeLimits.mapServerLimit<void>(() async => throw limit('documents')),
        throwsA(isA<DocumentLimitException>()),
      );
      await expectLater(
        FreeLimits.mapServerLimit<void>(() async => throw StateError('x')),
        throwsA(isA<StateError>()),
      );
      expect(await FreeLimits.mapServerLimit(() async => 7), 7);
    });
  });
}
