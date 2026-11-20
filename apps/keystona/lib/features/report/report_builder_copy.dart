import 'models/report_config.dart';

/// Copy of the report builder and the project picker (kit ReportBuilder and
/// ReportProjects). Lines marked "Invented" are not drawn in the kit.
abstract final class ReportBuilderCopy {
  static const String back = 'Home profile';
  static const String premiumPill = '★ PREMIUM';
  static const String title = 'Home History Report';
  static const String lead =
      'One clean report of how this house has been cared for. You choose what goes in.';

  // Record card.
  static String recordTitle(int percent) => 'Record is $percent% complete';
  static String recordBody(int documented, int total) =>
      '$documented of $total entries have a receipt or document behind them.';

  /// Invented: the kit names "the roof install receipt"; the title comes from
  /// the report data.
  static String recordSuggestion(String title, int? percentAfter) =>
      percentAfter == null
      ? 'Add a receipt for $title'
      : 'Add a receipt for $title → $percentAfter%';

  // Who it's for.
  static const String whoLabel = 'WHO IT’S FOR';
  static const String whoHelp =
      'PICKS SENSIBLE SECTIONS AND PRIVACY · CHANGE ANYTHING BELOW';

  static const Map<ReportPurpose, (String, String)> purposes = {
    ReportPurpose.sell: ('Selling my home', 'For buyers and their agent'),
    ReportPurpose.insurance: (
      'Insurance or a claim',
      'Proof of condition and belongings',
    ),
    ReportPurpose.refi: (
      'Refinance or appraisal',
      'Upgrades and upkeep that add value',
    ),
    ReportPurpose.me: ('Just for me', 'Everything, nothing hidden'),
  };

  // What's in it.
  static const String sectionsLabel = 'WHAT’S IN IT';
  static String pages(int n) => n == 1 ? '1 PAGE' : '$n PAGES';
  static const String off = 'OFF';
  static const String chooseProjects = 'Choose projects ›';

  static const String glanceSub =
      'Facts, record score, totals, anything worth knowing';
  static const String glanceTitle = 'The house at a glance';
  static const String systemsTitle = 'Systems & upkeep';
  static const String systemsSub =
      'Ages, how they’ve been kept up, warranties, what’s coming';
  static const String improvementsTitle = 'Improvements';
  static const String logTitle = 'Full maintenance log';
  static const String belongingsTitle = 'Belongings & photos';
  static const String belongingsSub = 'Room-by-room photos for claims';
  static const String emergencyTitle = 'Emergency info';
  static const String emergencySub = 'Shutoffs, contacts — never for buyers';

  /// "3 of 4 finished · you pick".
  static String improvementsSub(int picked, int finished) =>
      '$picked of $finished finished · you pick';

  /// Invented: before the project list has loaded.
  static const String improvementsSubUnknown = 'You pick which projects';

  /// "Every entry, one line each · 47 entries".
  static String logSub(int? entries) => entries == null
      ? 'Every entry, one line each'
      : 'Every entry, one line each · $entries entries';

  // Money.
  static const String moneyLabel = 'MONEY';
  static const Map<ReportMoney, (String, String)> money = {
    ReportMoney.every: ('Every cost', 'EACH RECEIPT'),
    ReportMoney.totals: ('Totals only', 'BY SYSTEM + PROJECT'),
    ReportMoney.none: ('No money', 'DATES AND WORK ONLY'),
  };

  // Privacy.
  static const String privacyLabel = 'PRIVACY';
  static const String hidePriceTitle = 'Hide what I paid for the house';
  static const String hidePriceSub = 'PURCHASE PRICE AND MORTGAGE';
  static const String ownerTitle = 'Show “Owner” instead of names';
  static const String ownerSub = 'HOUSEHOLD AND CONTACT NAMES';
  static const String maskTitle = 'Mask serial and policy numbers';
  static const String maskSub = 'SHOWS ••••7719 INSTEAD';
  static const String interiorTitle = 'Leave out photos of the inside';
  static const String interiorSub = 'KEEPS SYSTEM LABELS AND BEFORE/AFTERS';

  // Documents.
  static const String documentsLabel = 'THE ACTUAL DOCUMENTS';
  static const Map<ReportAttachments, (String, String)> documents = {
    ReportAttachments.list: (
      'Just a list of them',
      'Titles and dates in the report · the files stay in Keystona',
    ),
    ReportAttachments.append: (
      'Add them to the end',
      'Receipts, warranties and permits as extra pages · about +18 pages',
    ),
    ReportAttachments.zip: (
      'Separate download',
      'A ZIP of the original files next to the report',
    ),
  };

  // Preview button.
  static String preview(int pages) =>
      'Preview · $pages ${pages == 1 ? 'page' : 'pages'}';

  /// Invented: the emergency section goes in a file only (D8).
  static const String emergencyNote =
      'EMERGENCY INFO GOES IN THE PDF ONLY · NO LINK OR QR CODE';

  // Errors (invented).
  static const String loadError = 'Could not load the report builder.';
  static const String noHomeTitle = 'Add your home first';
  static const String noHomeBody =
      'The Home History Report is built from your home’s record.';
  static const String noHomeAction = 'Set up my home';
  static const String projectsError = 'Could not load your projects.';

  // Projects sheet.
  static const String sheetTitle = 'Projects in the report';
  static const String sheetDone = 'Done';
  static const String sheetLead =
      'Each one gets a short entry: a before & after, what it cost, who did it and what’s on file.';
  static const String ownerReported = 'OWNER-REPORTED';
  static const String padded = 'Small DIY jobs can make a report look padded.';
  static const String stillGoing = 'STILL GOING';
  static const String stillGoingHelp =
      'HANDY IF YOU LIST BEFORE IT’S FINISHED · BUYERS SEE THE PLAN AND THE PERMIT';
  static const String noPhotos = 'NO PHOTOS';

  /// Invented: nothing finished yet.
  static const String sheetEmpty =
      'No finished projects yet. Finish a project and it can go in the report.';

  /// Invented: more than one project is still going.
  static String stillGoingMany(int n) => '$n projects still going';

  static String photos(int n) => n == 1 ? '1 PHOTO' : '$n PHOTOS';
  static String documentedCount(int x, int y) => '$x OF $y DOCUMENTED';
  static const String permitWarranty = 'PERMIT + WARRANTY';
  static const String permit = 'PERMIT';
  static const String warranty = 'WARRANTY';

  /// `PHASE 3 OF 5 · SHOWS AS "IN PROGRESS" IF YOU ADD IT`.
  static String phaseLine(int? phase, int total) => phase == null
      ? 'SHOWS AS “IN PROGRESS” IF YOU ADD IT'
      : 'PHASE $phase OF $total · SHOWS AS “IN PROGRESS” IF YOU ADD IT';

  // Home profile card.
  static const String cardTitle = 'Home History Report';
  static const String cardBody =
      'Your home’s record, ready to share when you sell.';

  /// Invented: appended when the report data names the next receipt.
  static String cardNext(String title) =>
      'Add a receipt for $title to finish it.';
}
