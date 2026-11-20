import '../../core/widgets/upgrade_sheet.dart';

/// Copy of the ProjectShare sheet (kit 5.24). Lines marked (invented) are not
/// drawn in the kit.
abstract final class ProjectShareCopy {
  static const title = 'Share this project';

  // Options (kit).
  static const pageTitle = 'Just this project';
  static const pageSub = 'A one-page link you can send to anyone';
  static const pairTitle = 'The before & after photo';
  static const pairSub = 'One image with the badges, ready for anywhere';
  static const reportTitle = 'In my Home History Report';
  static const reportSub = 'One short entry on the Improvements page';

  /// Under the image option when the project has no finished pair (invented).
  static const pairDisabledSub =
      'Add a before and an after photo to share this one'; // (invented)

  // SHOW switches (kit).
  static const showEyebrow = 'SHOW';
  static const costTitle = 'What it cost';
  static const whoTitle = 'Who did the work';
  static const notesTitle = 'My “next time” notes';
  static const costSub = 'TOTAL ONLY';
  static const notesHidden = 'HIDDEN BY DEFAULT';
  static const notesShown = 'SHOWN'; // (invented)
  static const you = 'YOU';
  static const justYou = 'JUST YOU'; // (invented)

  // CTAs (kit).
  static const copyLink = 'Copy link';
  static const shareImage = 'Share image';
  static const openReport = 'Open the report';

  /// Report option body (invented; the kit sentence needs to know the report
  /// already lists the project, which the link row does not carry).
  static const reportNote =
      'Add it from your Home History Report, under Improvements. '
      'Open the report to choose which projects go in.'; // (invented)

  // Link state (invented).
  static const linkReady = 'Link copied'; // (invented)
  static const linkActive = 'LINK ON · OPENS FOR 30 DAYS'; // (invented)
  static const turnOff = 'Turn off'; // (invented)
  static const turnedOff = 'Link turned off'; // (invented)
  static const turnOffFailed =
      'Couldn’t turn the link off. Try again.'; // (invented)

  // Errors (invented).
  static const needsConnection = 'Connect to the internet to share a link.';
  static const linkFailed = 'Couldn’t make the link. Try again.'; // (invented)
  static const imageFailed =
      'Couldn’t make the photo. Try again.'; // (invented)

  // Image badges (kit pill words).
  static const beforeBadge = 'BEFORE';
  static const afterBadge = 'AFTER';

  static String meta(String date, String? cost, int? photos) => [
    'FINISHED $date',
    ?cost,
    if (photos != null && photos > 0) '$photos PHOTOS',
  ].join(' · ');

  static String whoSub(List<String> companies) => companies.isEmpty
      ? justYou
      : '${companies.map((c) => c.toUpperCase()).join(', ')} · $you';

  static String costSubFor(String? total) =>
      total == null ? costSub : '$costSub · $total';

  /// Free plan gate for the link (invented; the kit has no tier sheet here).
  static const UpgradeSheetConfig linkGate = UpgradeSheetConfig(
    eyebrow: 'PREMIUM · SHARE A PROJECT',
    headline: 'Share this project with a link',
    body:
        'A one-page link anyone can open, with the before and after photos. '
        'Sharing the photo on its own stays free.',
    ctaLabel: 'Share links with Premium',
    triggerKey: 'project_share_link',
  );
}
