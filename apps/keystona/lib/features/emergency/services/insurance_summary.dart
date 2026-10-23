import 'package:intl/intl.dart';

import '../../../core/theme/aurora_emergency_insurance.dart';
import '../insurance_copy.dart';
import '../models/insurance_policy.dart';

/// Pure derivations for the Insurance list: yearly total, next renewal and the
/// display strings of a policy card. No Flutter, no I/O.
abstract final class InsuranceSummary {
  static final NumberFormat _money = NumberFormat.decimalPattern('en_US');
  static final DateFormat _monthDay = DateFormat('MMM d');
  static final DateFormat _monthDayYear = DateFormat('MMM d, y');

  static const int _monthsPerYear = 12;

  /// `premium_annual` holds the amount in `premium_frequency` units.
  static double? yearlyPremium(InsurancePolicy p) {
    final amount = p.premiumAnnual;
    if (amount == null) return null;
    return p.premiumFrequency == 'monthly' ? amount * _monthsPerYear : amount;
  }

  /// Sum of the yearly premiums of all [policies].
  static double yearlyTotal(List<InsurancePolicy> policies) =>
      policies.fold(0.0, (sum, p) => sum + (yearlyPremium(p) ?? 0));

  /// Whole days from [now] (date only) until the policy renews; negative when
  /// past; null without an expiration date.
  static int? daysUntilRenewal(InsurancePolicy p, DateTime now) {
    final d = p.expirationDate;
    if (d == null) return null;
    final today = DateTime(now.year, now.month, now.day);
    return DateTime(d.year, d.month, d.day).difference(today).inDays;
  }

  /// The policy that renews next (today or later), or null.
  static InsurancePolicy? nextRenewal(
    List<InsurancePolicy> policies,
    DateTime now,
  ) {
    InsurancePolicy? best;
    int? bestDays;
    for (final p in policies) {
      final days = daysUntilRenewal(p, now);
      if (days == null || days < 0) continue;
      if (bestDays == null || days < bestDays) {
        best = p;
        bestDays = days;
      }
    }
    return best;
  }

  static bool isRenewalSoon(int? days) =>
      days != null && days >= 0 && days <= AuroraInsurance.renewalSoonDays;

  /// "$1,680" (whole dollars; cents only when present).
  static String money(double amount) {
    final whole = amount == amount.roundToDouble();
    final f = whole ? _money : NumberFormat('#,##0.00', 'en_US');
    return '\$${f.format(amount)}';
  }

  /// "$1,680 / yr" or "$54 / mo", per the entered frequency.
  static String? premiumText(InsurancePolicy p) {
    final amount = p.premiumAnnual;
    if (amount == null) return null;
    final text = money(amount);
    return p.premiumFrequency == 'monthly'
        ? InsuranceCopy.perMonth(text)
        : InsuranceCopy.perYear(text);
  }

  /// "$2,500" or "$2,500 · 1% WIND".
  static String? deductibleText(InsurancePolicy p) {
    final amount = p.deductible;
    if (amount == null) return null;
    final text = money(amount);
    final wind = p.windDeductiblePct;
    if (wind == null) return text;
    final pct = wind == wind.roundToDouble()
        ? wind.toInt().toString()
        : wind.toString();
    return InsuranceCopy.deductibleWind(text, pct);
  }

  /// The renewal pill text, or null without a date.
  static String? renewalPill(InsurancePolicy p, DateTime now) {
    final d = p.expirationDate;
    final days = daysUntilRenewal(p, now);
    if (d == null || days == null) return null;
    if (days < 0) return InsuranceCopy.expired(_monthDayYear.format(d).toUpperCase());
    if (isRenewalSoon(days)) {
      return InsuranceCopy.renewsSoon(_monthDay.format(d).toUpperCase(), days);
    }
    return InsuranceCopy.renews(_monthDayYear.format(d).toUpperCase());
  }

  /// Rows of a card as (label, value), in kit order, skipping empty values.
  static List<({String label, String value})> rows(InsurancePolicy p) {
    final coverage = p.coverageAmount == null ? null : money(p.coverageAmount!);
    final premium = premiumText(p);
    final entries = switch (p.policyType) {
      'home_warranty' => [
          (label: InsuranceCopy.rowCovers, value: p.warrantyCovers),
          (
            label: InsuranceCopy.rowServiceFee,
            value: p.serviceFee == null
                ? null
                : InsuranceCopy.perVisit(money(p.serviceFee!)),
          ),
          (label: InsuranceCopy.rowPremium, value: premium),
        ],
      'umbrella' => [
          (label: InsuranceCopy.rowCoverage, value: coverage),
          (label: InsuranceCopy.rowPremium, value: premium),
        ],
      'homeowners' => [
          (label: InsuranceCopy.rowDwelling, value: coverage),
          (label: InsuranceCopy.rowDeductible, value: deductibleText(p)),
          (label: InsuranceCopy.rowPremium, value: premium),
        ],
      _ => [
          (label: InsuranceCopy.rowCoverage, value: coverage),
          (label: InsuranceCopy.rowDeductible, value: deductibleText(p)),
          (label: InsuranceCopy.rowPremium, value: premium),
        ],
    };
    return [
      for (final e in entries)
        if (e.value != null && e.value!.trim().isNotEmpty)
          (label: e.label, value: e.value!),
    ];
  }

  /// "STATEWIDE MUTUAL · HO-4471-882" (number omitted when empty).
  static String carrierLine(InsurancePolicy p) {
    final number = p.policyNumber?.trim();
    final line = number == null || number.isEmpty
        ? p.carrier
        : '${p.carrier} · $number';
    return line.toUpperCase();
  }

  static const List<String> _kindOrder = [
    'homeowners',
    'flood',
    'umbrella',
    'home_warranty',
    'earthquake',
  ];

  /// Policies in kit order (homeowners, flood, umbrella, warranty, ...).
  static List<InsurancePolicy> sorted(List<InsurancePolicy> policies) {
    int rank(InsurancePolicy p) {
      final i = _kindOrder.indexOf(p.policyType);
      return i < 0 ? _kindOrder.length : i;
    }

    return [...policies]..sort((a, b) => rank(a).compareTo(rank(b)));
  }

  /// True when no active flood policy exists (the NOT COVERED card shows).
  static bool floodMissing(List<InsurancePolicy> policies) =>
      !policies.any((p) => p.policyType == 'flood');
}
