import '../../core/theme/aurora_emergency_insurance.dart';

/// Copy for InsuranceList and AddInsurance. Kit text is exact (uppercase where
/// the kit draws it uppercase); entries marked "invented" are not in the kit.
abstract final class InsuranceCopy {
  // ─── List ───────────────────────────────────────────────────────────────────
  static const String back = 'Emergency';
  static const String add = '+ Add';
  static const String title = 'Insurance';
  static const String yearlyLabel = 'A YEAR, ALL';
  static const String nextRenewalLabel = 'NEXT RENEWAL';
  static const String claimsLine = 'Claims line';
  static const String policyPdf = 'Policy PDF';
  static const String notCovered = 'NOT COVERED';
  static const String floodTitle = 'Flood';
  static const String floodBody = 'Homeowners doesn’t cover flooding.';
  static const String floodAction = 'Add a flood policy';

  static const String rowDwelling = 'DWELLING';
  static const String rowCoverage = 'COVERAGE';
  static const String rowDeductible = 'DEDUCTIBLE';
  static const String rowPremium = 'PREMIUM';
  static const String rowCovers = 'COVERS';
  static const String rowServiceFee = 'SERVICE FEE';

  /// "1428 ELM HOLLOW · 3 POLICIES" (address omitted when unknown).
  static String eyebrow({String? address, required int count}) {
    final policies = count == 1 ? '1 POLICY' : '$count POLICIES';
    final street = address?.trim();
    return street == null || street.isEmpty
        ? policies
        : '${street.toUpperCase()} · $policies';
  }

  /// "$2,638" tile caption: "A YEAR, ALL 3".
  static String yearlyCaption(int count) => '$yearlyLabel $count';

  /// "8 days" / "1 day" / "Today".
  static String daysValue(int days) => switch (days) {
    0 => 'Today',
    1 => '1 day',
    _ => '$days days',
  };

  /// "Homeowners renews in 8 days" (invented wording for 0 and 1 day).
  static String nudgeTitle(String kind, int days) => switch (days) {
    0 => '$kind renews today',
    1 => '$kind renews tomorrow',
    _ => '$kind renews in $days days',
  };

  /// Nudge body. Kit: "Last year it went up 11%. Worth getting one other
  /// quote." The price-history claim is dropped (no history); invented.
  static const String nudgeBody = 'Worth getting one other quote.';

  static String perYear(String amount) => '$amount / yr';
  static String perMonth(String amount) => '$amount / mo';
  static String perVisit(String amount) => '$amount a visit';
  static String deductibleWind(String amount, String pct) =>
      '$amount · $pct% WIND';

  /// "RENEWS OCT 13 · IN 8 DAYS" inside the window, "RENEWS MAR 2, 2027"
  /// outside it. [date] is already formatted.
  static String renewsSoon(String date, int days) =>
      'RENEWS $date · ${days == 0 ? 'TODAY' : 'IN ${daysValue(days).toUpperCase()}'}';
  static String renews(String date) => 'RENEWS $date';

  /// Invented: a date in the past.
  static String expired(String date) => 'EXPIRED $date';

  // ─── States ─────────────────────────────────────────────────────────────────
  // Empty copy is the Empty States Catalog entry "Insurance quick reference".
  static const String emptyTitle = 'No insurance info yet';
  static const String emptyBody =
      'Add your policy number and claims phone for quick access during '
      'emergencies.';
  static const String emptyAction = 'Add a policy'; // invented
  static const String loadError = 'Couldn’t load your insurance.'; // invented

  // ─── Actions ────────────────────────────────────────────────────────────────
  static const String menuEdit = 'Edit policy'; // invented
  static const String menuDelete = 'Delete policy'; // invented
  static const String deleted = 'Policy deleted'; // invented
  static const String deleteFailed = 'Couldn’t delete the policy.'; // invented
  static const String needsConnection =
      'You need a connection to change insurance.'; // invented
  static const String needsConnectionSub =
      'You can still read your policies.'; // invented
  static const String callFailed = 'Couldn’t start the call.'; // invented

  // ─── Form ───────────────────────────────────────────────────────────────────
  static const String cancel = 'Cancel';
  static const String addTitle = 'Add a policy';
  static const String editTitle = 'Edit policy'; // invented
  static const String save = 'Save';
  static const String saveFailed = 'Couldn’t save the policy.'; // invented
  static const String scanTitle = 'Scan the declarations page';
  static const String scanBody =
      'We’ll fill in the company, policy number, dates and amounts.';
  static const String scanTag = '★ PREMIUM';
  static const String scanFailed = 'Scanning isn’t available yet.'; // invented
  static const String kindLabel = 'KIND OF POLICY';
  static const String company = 'COMPANY';
  static const String companyHint = 'e.g. Statewide Mutual';
  static const String policyNumber = 'POLICY NUMBER';
  static const String policyNumberHint = 'On your declarations page';
  static const String coverage = 'COVERAGE';
  static const String deductible = 'DEDUCTIBLE';
  static const String premium = 'PREMIUM';
  static const String dollarHint = '\$';
  static const String paidLabel = 'PAID';
  static const String yearly = 'Yearly';
  static const String monthly = 'Monthly';
  static const String renewsOn = 'RENEWS ON';
  static const String renewsHint = 'MM / DD / YYYY';
  static const String claimsPhone = 'CLAIMS PHONE';
  static const String claimsHint = 'Shows a call button in Emergency';
  static const String agent = 'AGENT';
  static const String agentPhone = 'AGENT PHONE';
  static const String optional = 'Optional';
  static const String remindLabel = 'REMIND ME BEFORE IT RENEWS';
  static const String helpEmpty =
      'WE’LL REMIND YOU TO SHOP AROUND BEFORE THIS DATE';
  static const String amountInvalid = 'Numbers only'; // invented
  static const String companyMissing = 'Add the company.';
  static const String policyNumberMissing = 'Add the policy number.';
  static const String renewsMissing = 'Add the renewal date.';
  static const String helpBadDate = 'USE MM / DD / YYYY';
  static String helpReminder(int? days) =>
      days == null ? helpEmpty : 'REMINDER SET FOR $days DAYS BEFORE';

  /// Invented: PDF link row (the kit form has none; the list needs it).
  static const String pdfLabel = 'POLICY PDF';
  static const String pdfPlaceholder = 'Link a PDF from Documents';
  static const String pdfPickerTitle = 'Link policy document';
  static const String pdfPickerEmpty =
      'No PDF documents yet. Upload your policy as a PDF to link it here.';
  static const String pdfPickerError = 'Couldn’t load documents.';
  static const String pdfClear = 'Remove link';
  static const String deleteButton = 'Delete policy'; // invented

  /// Kind chips: label per `policy_type`, in kit order (no "Other").
  static const List<({String value, String label})> kinds = [
    (value: 'homeowners', label: 'Homeowners'),
    (value: 'flood', label: 'Flood'),
    (value: 'umbrella', label: 'Umbrella'),
    (value: 'home_warranty', label: 'Home warranty'),
    (value: 'earthquake', label: 'Earthquake'),
  ];

  static String kindName(String value) => kinds
      .firstWhere(
        (k) => k.value == value,
        orElse: () => (value: value, label: value),
      )
      .label;

  /// "60 days", "30 days", "2 weeks".
  static String reminderLabel(int days) =>
      days == AuroraInsurance.reminderDays.last ? '2 weeks' : '$days days';
}
