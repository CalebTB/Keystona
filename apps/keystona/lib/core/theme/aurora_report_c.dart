import 'package:flutter/painting.dart';


/// Home History Report Track B tokens: the Preview and Share screens and the
/// PDF section pages. PDF sizes are points on a US Letter page (see
/// `AuroraReportA`); screen sizes are logical px at the 390 pt reference.
abstract final class AuroraReportC {
  // Preview screen.
  /// Grey desk the paper pages sit on (kit `#E9EAF0`).
  static const Color previewDesk = Color(0xFFE9EAF0);
  static const double pageAspect = 8.5 / 11;
  static const double pageGap = 16;
  static const double pageSideInset = 26;
  static const double pageMaxWidth = 520;
  static const double pageShadowBlur = 12;
  static const double pageShadowDy = 2;
  static const Color pageShadow = Color(0x26071238);
  static const double topBarMinHeight = 56;
  static const double skeletonBarHeight = 12;
  static const double skeletonGap = 10;
  static const double skeletonBandHeight = 84;

  // Share sheet.
  static const double wayIconBox = 42;
  static const double wayIconGlyph = 20;
  static const double wayBorder = 2;
  static const double pdfBadgeWidth = 40;
  static const double pdfBadgeHeight = 48;
  static const double qrView = 160;
  static const double qrExport = 720;
  static const double qrExportQuiet = 48;
  static const double qrQuiet = 12;
  static const double linkFieldMinHeight = 44;
  static const double disabledOpacity = 0.45;
  static const double sectionGap = 20;
  static const double optionGap = 8;
  static const int linkKeepStart = 24;
  static const int linkKeepEnd = 8;

  // Raster of the PDF pages for the preview (dots per inch).
  static const double rasterDpi = 110;

  // Longest the preview waits for one rasterised page before giving up.
  static const Duration rasterPageTimeout = Duration(seconds: 20);

  // PDF section pages.
  static const double coverBandHeight = 110;
  static const double statTileRadius = 5;
  static const double statTilePad = 8;
  static const double statTileGap = 6;
  static const double statValueSize = 17;
  static const double sunDiameter = 150;
  static const double sunOffsetX = 40;
  static const double sunOffsetY = 60;
  static const double lifeBarHeight = 4;
  static const double lifeBarRadius = 2;
  static const double lifeBarFraction = 0.5;
  static const double lifeBarStroke = 0.5;
  static const double photoWidth = 96;
  static const double photoHeight = 64;
  static const double thumbWidth = 70;
  static const double thumbHeight = 48;
  static const double badgePad = 2;
  static const double badgeRadius = 2;
  static const double tableRuleGap = 5;
  static const double yearColumn = 36;
  static const double costColumn = 70;
  static const double dateColumn = 56;
  static const double noteBoxRadius = 5;
  static const double noteBoxPad = 8;
  static const double noteBoxBorder = 1;

  /// Largest edge of an embedded photo, px, and its JPEG quality. Re-encoding
  /// drops EXIF (and GPS).
  static const int photoMaxEdge = 900;
  static const int photoQuality = 70;

  /// At most this many photos go into one PDF (size cap, risk 5).
  static const int photoCap = 24;

  /// Rows kept on the glance "worth knowing" list.
  static const int worthKnowingCap = 3;

  /// Refresh at most this often (D3).
  static const Duration refreshEvery = Duration(hours: 6);
  static const Duration pdfTimeout = Duration(seconds: 60);

  /// 30 days and after-closing padding (D6): closing date + this many days.
  static const int closingGraceDays = 7;
  static const int closingPickerYears = 3;
  static const Duration defaultExpiry = Duration(days: 30);

}
