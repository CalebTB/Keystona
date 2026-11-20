/// Copy shared by the report tracks (kit text where drawn). Builder, Share and
/// ProjectShare keep their own copy files.
abstract final class ReportCopy {
  static const String brand = 'Keystona';
  static const String pdfCreator = 'Keystona';

  // Who it's for (kit, ReportBuilder).
  static const String purposeSellTitle = 'Selling my home';
  static const String purposeSellSub = 'For buyers and their agent';
  static const String purposeInsuranceTitle = 'Insurance or a claim';
  static const String purposeInsuranceSub = 'Proof of condition and belongings';
  static const String purposeRefiTitle = 'Refinance or appraisal';
  static const String purposeRefiSub = 'Upgrades and upkeep that add value';
  static const String purposeMeTitle = 'Just for me';
  static const String purposeMeSub = 'Everything, nothing hidden';

  // Preview header label per purpose (mono, shown uppercase by the caller).
  static const String purposeSellLabel = 'For buyers';
  static const String purposeInsuranceLabel = 'For insurance';
  static const String purposeRefiLabel = 'For a refinance';
  static const String purposeMeLabel = 'For me';

  // PDF chrome.
  static const String pdfTitle = 'Home History Report';
  static const String pdfFooterLabel = 'HOME HISTORY REPORT';
  static const String pdfTrustDocumented = 'Documented — proof on file';
  static const String pdfTrustOwnerReported = 'Owner-reported';
  static const String pdfDisclaimer =
      'Prepared by the owner using Keystona. Not a home inspection.';

  /// `REPORT KS-7HX2Q · OCT 5, 2026`.
  static String pdfHeaderRight(String displayCode, String dateLabel) =>
      'REPORT $displayCode · ${dateLabel.toUpperCase()}';

  // Errors (snackbars, 4 s). Never the raw exception.
  static const String errorPremium =
      'The Home History Report is a Premium feature.';
  static const String errorStale =
      'Your records changed while the report was being made. Trying again.';
  static const String errorEmergencyLink =
      'Emergency info can only go in a PDF file, not a link or QR code.';
  static const String errorNotFound = 'That report is no longer available.';
  static const String errorInvalid =
      'Something in the report settings was not accepted. Please try again.';
  static const String errorGeneric =
      'Could not make the report. Please try again.';
  static const String retry = 'Try again';

  // Placeholder screens until Tracks A and B land.
  static const String builderPlaceholder = 'Home History Report';
  static const String previewPlaceholder = 'Preview';
}
