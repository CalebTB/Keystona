import 'package:flutter/painting.dart' show FontWeight;

/// Sprint 9 Track C tokens: the ProjectShare sheet (logical px at the 390 pt
/// reference, read through `context.aurora`), the one-page project PDF (PDF
/// points on US Letter) and the before / after image composer (output pixels).
abstract final class AuroraReportD {
  // ── ProjectShare sheet ────────────────────────────────────────────────────

  /// Project thumbnail at the top of the sheet.
  static const double thumb = 64;

  /// Option card: radio circle, inner dot, ring widths.
  static const double radio = 22;
  static const double radioDot = 10;
  static const double radioBorderOn = 2;
  static const double radioBorderOff = 1.5;
  static const double ringOn = 2;
  static const double ringOff = 1;
  static const double radioTopInset = 1;

  /// Minimum height of a SHOW row.
  static const double switchRowMin = 58;

  /// Check disc on the "already in your report" note.
  static const double noteDisc = 22;
  static const double noteIcon = 12;
  static const double noteBorder = 1.5;

  /// Faded look of an option that cannot be chosen.
  static const double disabledOpacity = 0.45;

  // ── Project PDF (points) ──────────────────────────────────────────────────

  static const double pdfTitleGap = 4;
  static const double pdfPhotoHeight = 190;
  static const double pdfPhotoGap = 10;
  static const double pdfPhotoRadius = 8;
  static const double pdfLabelPad = 5;
  static const double pdfLabelInset = 8;
  static const double pdfFactLabelWidth = 120;
  static const double pdfRuleGap = 8;
  static const double pdfQrGap = 14;
  static const double pdfFactPad = 3;
  static const double pdfPillRadius = 99;

  /// Longest next-time note the page prints (the rest is cut with an ellipsis).
  static const int pdfNotesMaxChars = 600;

  // ── Pair image composer (pixels) ──────────────────────────────────────────

  /// One half of the image: width x height (4:5), so the pair is 2:1.25.
  static const double halfWidth = 800;
  static const double halfHeight = 1000;
  static const double gutter = 12;

  /// Badge: inset from the photo corner, padding, text size, weight.
  static const double badgeInset = 28;
  static const double badgePadH = 26;
  static const double badgePadV = 14;
  static const double badgeFont = 38;
  static const double badgeLetterSpacing = 2;
  static const FontWeight badgeWeight = FontWeight.w700;

  /// Fallback behind a photo that fails to decode: ink mixed into paper.
  static const double missingPhotoInk = 0.08;
}
