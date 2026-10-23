import 'package:flutter/widgets.dart';

import '../../../core/theme/aurora_emergency_insurance.dart';
import '../models/insurance_policy.dart';

/// Field state and validation of the AddInsurance form. Pure Dart apart from
/// the text controllers it owns; the screen only composes widgets around it.
class InsuranceFormController extends ChangeNotifier {
  InsuranceFormController({InsurancePolicy? existing}) {
    final p = existing;
    kind = p?.policyType ?? InsuranceFormController.defaultKind;
    frequency = p?.premiumFrequency ?? yearly;
    reminderDays = p == null
        ? AuroraInsurance.defaultReminderDays
        : p.renewalReminderDays;
    linkedDocumentId = p?.linkedDocumentId;
    carrier.text = p?.carrier ?? '';
    policyNumber.text = p?.policyNumber ?? '';
    coverage.text = _amount(p?.coverageAmount);
    deductible.text = _amount(p?.deductible);
    premium.text = _amount(p?.premiumAnnual);
    renews.text = p?.expirationDate == null ? '' : formatDate(p!.expirationDate!);
    claims.text = p?.claimsPhone ?? '';
    agent.text = p?.agentName ?? '';
    agentPhone.text = p?.agentPhone ?? '';
    for (final c in controllers) {
      c.addListener(notifyListeners);
    }
  }

  static const String defaultKind = 'homeowners';
  static const String yearly = 'yearly';
  static const String monthly = 'monthly';

  static const int _earliestYear = 1900;
  static const int _latestYear = 2100;
  static const int _dateDigits = 8;
  static const int _monthDigits = 2;
  static const int _yearStart = 4;

  final carrier = TextEditingController();
  final policyNumber = TextEditingController();
  final coverage = TextEditingController();
  final deductible = TextEditingController();
  final premium = TextEditingController();
  final renews = TextEditingController();
  final claims = TextEditingController();
  final agent = TextEditingController();
  final agentPhone = TextEditingController();

  late String kind;
  late String frequency;

  /// 60, 30 or 14; null = no reminder (an existing policy without one).
  int? reminderDays;
  String? linkedDocumentId;
  String? linkedDocumentName;

  List<TextEditingController> get controllers => [
        carrier,
        policyNumber,
        coverage,
        deductible,
        premium,
        renews,
        claims,
        agent,
        agentPhone,
      ];

  void setKind(String value) {
    kind = value;
    notifyListeners();
  }

  void setFrequency(String value) {
    frequency = value;
    notifyListeners();
  }

  void setReminder(int days) {
    reminderDays = days;
    notifyListeners();
  }

  void setDocument(String? id, String? name) {
    linkedDocumentId = id;
    linkedDocumentName = name;
    notifyListeners();
  }

  // ─── Validation ─────────────────────────────────────────────────────────────

  /// The renewal date typed as MM / DD / YYYY, or null when incomplete or not
  /// a real calendar date.
  DateTime? get renewalDate => parseDate(renews.text);

  bool get renewsEmpty => renews.text.trim().isEmpty;

  /// Typed but not a valid date (drives the "USE MM / DD / YYYY" help).
  bool get renewsInvalid => !renewsEmpty && renewalDate == null;

  /// Every amount field is empty or a number.
  bool get amountsValid => [coverage, deductible, premium]
      .every((c) => c.text.trim().isEmpty || parseAmount(c.text) != null);

  /// Save is enabled with a company, a policy number and a valid renewal date
  /// (and no unreadable amount).
  bool get isReady =>
      carrier.text.trim().isNotEmpty &&
      policyNumber.text.trim().isNotEmpty &&
      renewalDate != null &&
      amountsValid;

  // ─── Output ─────────────────────────────────────────────────────────────────

  /// Column map for add/update. Empty optional fields are sent as null so an
  /// edit can clear them.
  Map<String, dynamic> toColumns() {
    final date = renewalDate!;
    return {
      'policy_type': kind,
      'carrier': carrier.text.trim(),
      'policy_number': policyNumber.text.trim(),
      'coverage_amount': parseAmount(coverage.text),
      'deductible': parseAmount(deductible.text),
      'premium_annual': parseAmount(premium.text),
      'premium_frequency': frequency,
      'expiration_date': dateColumn(date),
      'claims_phone': _text(claims),
      'agent_name': _text(agent),
      'agent_phone': _text(agentPhone),
      'renewal_reminder_days': reminderDays,
      'linked_document_id': linkedDocumentId,
    };
  }

  String? _text(TextEditingController c) {
    final v = c.text.trim();
    return v.isEmpty ? null : v;
  }

  // ─── Pure helpers ───────────────────────────────────────────────────────────

  static String _amount(double? v) {
    if (v == null) return '';
    return v == v.roundToDouble() ? v.toInt().toString() : v.toString();
  }

  /// "1,250" / "$1,250" -> 1250.0; null when empty or not a number.
  static double? parseAmount(String raw) {
    final cleaned = raw.replaceAll(RegExp(r'[\$,\s]'), '');
    if (cleaned.isEmpty) return null;
    return double.tryParse(cleaned);
  }

  /// "04 / 18 / 2027" (also "04/18/2027") -> a date, null when invalid.
  static DateTime? parseDate(String raw) {
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    if (digits.length != _dateDigits) return null;
    final month = int.parse(digits.substring(0, _monthDigits));
    final day = int.parse(digits.substring(_monthDigits, _yearStart));
    final year = int.parse(digits.substring(_yearStart));
    if (year < _earliestYear || year > _latestYear) return null;
    final date = DateTime(year, month, day);
    if (date.month != month || date.day != day) return null;
    return date;
  }

  /// "04 / 18 / 2027".
  static String formatDate(DateTime d) {
    String two(int v) => v.toString().padLeft(_monthDigits, '0');
    return '${two(d.month)} / ${two(d.day)} / ${d.year}';
  }

  /// `YYYY-MM-DD` for DATE columns.
  static String dateColumn(DateTime d) => d.toIso8601String().split('T').first;

  @override
  void dispose() {
    for (final c in controllers) {
      c.removeListener(notifyListeners);
      c.dispose();
    }
    super.dispose();
  }
}
