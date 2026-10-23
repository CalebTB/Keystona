import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/features/emergency/services/insurance_summary.dart';

import '../support/insurance_fixtures.dart';

void main() {
  test('yearly total annualises monthly premiums', () {
    final total = InsuranceSummary.yearlyTotal([
      policy(premium: 1680),
      policy(id: 'p2', type: 'umbrella', premium: 310),
      policy(id: 'p3', type: 'home_warranty', premium: 54, frequency: 'monthly'),
    ]);
    expect(total, 2638);
    expect(InsuranceSummary.money(total), '\$2,638');
  });

  test('premium text follows the entered frequency', () {
    expect(InsuranceSummary.premiumText(policy(premium: 1680)), '\$1,680 / yr');
    expect(
      InsuranceSummary.premiumText(policy(premium: 54, frequency: 'monthly')),
      '\$54 / mo',
    );
  });

  test('deductible shows the wind percent', () {
    expect(
      InsuranceSummary.deductibleText(policy(deductible: 2500, wind: 1)),
      '\$2,500 · 1% WIND',
    );
  });

  test('next renewal is the soonest upcoming one', () {
    final next = InsuranceSummary.nextRenewal([
      policy(id: 'a', daysFromNow: 90),
      policy(id: 'b', daysFromNow: 8),
      policy(id: 'c', daysFromNow: -3),
      policy(id: 'd', daysFromNow: null),
    ], kNow);
    expect(next?.id, 'b');
  });

  test('renewal pill words the urgency', () {
    expect(
      InsuranceSummary.renewalPill(policy(daysFromNow: 8), kNow),
      'RENEWS OCT 13 · IN 8 DAYS',
    );
    expect(
      InsuranceSummary.renewalPill(policy(daysFromNow: 150), kNow),
      'RENEWS MAR 4, 2027',
    );
    expect(
      InsuranceSummary.renewalPill(policy(daysFromNow: -2), kNow),
      startsWith('EXPIRED'),
    );
    expect(InsuranceSummary.renewalPill(policy(daysFromNow: null), kNow), isNull);
  });

  test('rows follow the kind and skip empty values', () {
    final home = InsuranceSummary.rows(policy());
    expect(home.map((r) => r.label), ['DWELLING', 'DEDUCTIBLE', 'PREMIUM']);
    final umbrella = InsuranceSummary.rows(
      policy(type: 'umbrella', deductible: null),
    );
    expect(umbrella.map((r) => r.label), ['COVERAGE', 'PREMIUM']);
  });

  test('flood gap shows until a flood policy exists', () {
    expect(InsuranceSummary.floodMissing([policy()]), isTrue);
    expect(
      InsuranceSummary.floodMissing([policy(), policy(id: 'f', type: 'flood')]),
      isFalse,
    );
  });
}
