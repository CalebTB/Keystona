import 'models/home_report.dart';

/// Copy for the Preview screen and the Share sheet. Kit text where drawn;
/// lines marked "invented" are not in the kit.
abstract final class ReportShareCopy {
  // Preview (kit).
  static const String previewTitle = 'Preview';
  static const String edit = 'Edit';
  static const String change = 'Change';
  static const String shareReport = 'Share the report';
  static const String previewEnd =
      'THAT’S THE WHOLE REPORT · THE LINK OPENS ANY LINE\nTO ITS RECEIPT, PHOTOS OR FULL LOG';
  static String previewSubtitle(String purposeLabel, int pages) =>
      '${purposeLabel.toUpperCase()} · $pages ${pages == 1 ? 'PAGE' : 'PAGES'}';

  // Preview states (invented).
  static const String previewErrorTitle = 'We couldn’t build the preview';
  static const String previewErrorBody =
      'Your records are safe. Check your connection and try again.';
  static const String previewMissingProperty =
      'Open the report from your Home profile to preview it.';
  static const String previewRendering = 'Building your report';
  static String pageLabel(int n, int of) => 'Page $n of $of';

  // Share sheet (kit).
  static const String sheetTitle = 'Share the report';
  static const String cancel = 'Cancel';
  static const String wayLinkTitle = 'A live link';
  static const String wayLinkSub =
      'Best for buyers and agents. You can turn it off any time.';
  static const String wayPdfTitle = 'A PDF file';
  static const String wayPdfSub =
      'Email it, AirDrop it, or print it for the folder at closing.';
  static const String wayQrTitle = 'A QR code';
  static const String wayQrSub =
      'For the listing flyer — scans open the live link.';
  static const String copy = 'Copy';
  static const String pdfBadge = 'PDF';
  static const String whatTheySee = 'WHAT THEY SEE';
  static const String modeLive = 'Stays up to date';
  static const String modeFrozen = 'Today’s version';
  static const String modeLiveHelp =
      'NEW RECORDS SHOW UP AS YOU ADD THEM · SAME SECTIONS AND PRIVACY';
  static String modeFrozenHelp(String date) =>
      'FROZEN AS OF ${date.toUpperCase()} · GOOD FOR A SIGNED DISCLOSURE PACKET';
  static const String linkStops = 'LINK STOPS WORKING';
  static const String expiry30 = 'In 30 days';
  static const String expiryClosing = 'After closing';
  static const String expiryNever = 'Never';
  static const String turnOff = 'Turn off';
  static const String qrCaption =
      'For the listing flyer or the counter at an open house';
  static const String saveImage = 'Save image';
  static const String printSign = 'Print a sign';
  static const String ctaLink = 'Copy & share link';
  static const String ctaPdf = 'Share PDF';
  static const String ctaQr = 'Share QR code';
  static String idFooter(String code, String host) =>
      'EVERY REPORT HAS AN ID BUYERS CAN CHECK · ${code.toUpperCase()} · ${host.toUpperCase()}';

  static String pdfMeta(int pages, String size) =>
      '$pages ${pages == 1 ? 'PAGE' : 'PAGES'} · $size · A SNAPSHOT OF TODAY';

  static String expiryLabel(ReportExpiry e) => switch (e) {
    ReportExpiry.days30 => expiry30,
    ReportExpiry.closing => expiryClosing,
    ReportExpiry.never => expiryNever,
  };

  // Invented.
  static const String linkNotMadeYet = 'Your link is made when you share';
  static const String emergencyNoLink =
      'This report has Emergency info, so it can only go as a PDF file. Turn that section off to use a link or QR code.';
  static const String notOpenedYet = 'Not opened yet';
  static String opened(int times, String? last) {
    final base = 'Opened $times ${times == 1 ? 'time' : 'times'}';
    return last == null ? base : '$base · last opened $last';
  }

  static const String turnOffNote =
      'Turning it off stops the link. A PDF or a preview someone already saved stays with them.';
  static const String linkCopied = 'Link copied';
  static const String linkOff = 'Link turned off';
  static const String turnOffFailed =
      'Could not turn it off. Please try again.';
  static const String sharePreparing = 'Getting your report ready';
  static const String qrSaveSubject = 'Home History Report QR code';
  static const String pickClosingHelp = 'When is closing?';
  static const String zipTitle = 'Original files (ZIP)';
  static const String zipNone = 'No original files to add.';

  /// Friendly relative time ("just now", "2 hrs ago", "3 days ago").
  static String ago(DateTime then, DateTime now) {
    final d = now.difference(then);
    if (d.inMinutes < 1) return 'just now';
    if (d.inMinutes < 60) return '${d.inMinutes} min ago';
    if (d.inHours < 24) return '${d.inHours} hrs ago';
    final days = d.inDays;
    return '$days ${days == 1 ? 'day' : 'days'} ago';
  }
}
