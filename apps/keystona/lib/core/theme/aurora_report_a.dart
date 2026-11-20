import 'aurora_colors.dart';

/// Home History Report PDF tokens (Sprint 9 foundation). Sizes are PDF points
/// on a US Letter page (612 x 792); they are not scaled by `context.aurora`
/// because a PDF has no screen. Colours reuse [AuroraColors].
abstract final class AuroraReportA {
  // Page frame.
  static const double pageMargin = 40;
  static const double headerGap = 14;
  static const double footerGap = 10;
  static const double sectionGap = 16;
  static const double rowGap = 6;

  // Type.
  static const double titleSize = 26;
  static const double headingSize = 18;
  static const double bodySize = 10;
  static const double smallSize = 8;
  static const double monoSize = 7.5;
  static const double monoLetterSpacing = 0.6;

  // Trust marks and QR.
  static const double checkSize = 9;
  static const double checkStroke = 1.4;
  static const double ringStroke = 0.9;
  static const double qrSize = 72;
  static const double coverBandRadius = 10;
  static const double coverBandPad = 18;
  static const double ruleWidth = 0.6;

  // Placeholder screens and link field.
  static const double placeholderGap = 12;

  // Palette handed to the PDF (same ink and accents as the app).
  static const paper = AuroraColors.paper;
  static const ink = AuroraColors.ink;
  static const inkSoft = AuroraColors.inkSecondary;
  static const rule = AuroraColors.inkBorder;
  static const cobalt = AuroraColors.cobalt;
  static const coral = AuroraColors.coral;
  static const olive = AuroraColors.olive;
  static const amber = AuroraColors.amber;
  static const lime = AuroraColors.lime;
}
