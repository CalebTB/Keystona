import 'package:flutter/material.dart';

import 'aurora_colors.dart';

/// Sprint 5 Track A (Projects tab, new project, detail, finished) sizes, in
/// logical px at the 390 pt reference width. Read through `context.aurora`;
/// use as minimums (cards grow with text, never get a fixed height).
abstract final class AuroraProjectSizes {
  // ── Page ──────────────────────────────────────────────────────────────────

  /// Top and bottom padding of the tab screens.
  static const double pageTop = 28;
  static const double pageBottom = 28;

  // ── Projects list ─────────────────────────────────────────────────────────

  /// Cover thumbnail on a list card.
  static const double coverThumb = 48;

  /// Blueprint grid cell on the thumbnail / on the large cover.
  static const double thumbGridCell = 11;
  static const double coverGridCell = 22;

  /// Segmented phase bar and budget bar on a list card.
  static const double barHeight = 5;
  static const double barGap = 3;

  /// Same bars on the detail summary card and the empty example.
  static const double barHeightLg = 6;
  static const double barGapLg = 4;

  /// Minimum width of the "PHASE 1/4" and "$1,100" labels (bars line up).
  static const double barLabelMin = 64;

  /// Minimum width of the right status text ("9 DAYS BEHIND").
  static const double barStatusMin = 74;

  /// Above this text scale the bar rows stack (words over bar).
  static const double stackTextScale = 1.3;

  /// Gap between the rows inside a list card.
  static const double cardRowGap = 9;

  /// Minimum height of a quiet "Later" row.
  static const double laterRowMin = 60;

  /// Round + button in the header.
  static const double addButton = 44;

  /// Chevron on rows.
  static const double chevron = 16;

  /// Check tile on the "Finished" row.
  static const double finishedTile = 36;

  /// Minimum height of the "N projects completed this year" row.
  static const double completedRowMin = 44;

  /// Minimum height of the "3 more steps" row.
  static const double moreStepsMin = 32;

  // ── Skeletons ─────────────────────────────────────────────────────────────

  /// Shimmer block heights (the blocks mirror the loaded layout).
  static const double skeletonLine = 10;
  static const double skeletonTitle = 22;
  static const double skeletonNextStep = 180;
  static const double skeletonCard = 72;
  static const double skeletonSummary = 150;
  static const double skeletonRow = 60;
  static const double skeletonCover = 132;

  /// Share of the width the header blocks take.
  static const double skeletonLineFraction = 0.55;
  static const double skeletonTitleFraction = 0.4;

  // ── Empty showcase ────────────────────────────────────────────────────────

  /// Ghost example card cover height.
  static const double exampleCover = 84;

  /// Ghost example opacity (kit draws it at 35%).
  static const double exampleOpacity = 0.35;

  /// Minimum height of a "start from a type" tile.
  static const double typeTileMin = 52;

  static const double typeTileGlyph = 20;

  // ── Detail ────────────────────────────────────────────────────────────────

  /// Gap between the blocks of the detail and finished screens.
  static const double blockGap = 18;

  /// Minimum height of the blueprint cover and its width / height ratio
  /// (390 pt wide: 132 pt tall at the reference width).
  static const double detailCoverMin = 132;
  static const double detailCoverAspect = 358 / 132;

  /// Phase mark (done check / now ring / future ring) and its inner dot.
  static const double phaseMark = 24;
  static const double phaseMarkDot = 8;
  static const double phaseMarkRing = 2;

  /// Next-step circle and its tap area.
  static const double stepCircle = 24;

  /// Next-step card minimum height.
  static const double stepCardMin = 64;

  /// Segmented control (Phases / Budget / Photos) segment height.
  static const double segmentHeight = 36;

  /// Segment height of the finished screen's tab row.
  static const double segmentHeightSm = 34;

  /// Icon tile on the "More" rows.
  static const double moreTile = 36;
  static const double moreTileGlyph = 18;

  /// Minimum height of a "More" row.
  static const double moreRowMin = 60;

  // ── Finished ──────────────────────────────────────────────────────────────

  /// Trophy circle on the banner.
  static const double bannerIcon = 44;
  static const double bannerIconGlyph = 22;

  /// Before / after tile aspect (width / height).
  static const double pairAspect = 3 / 4;

  /// Gap between before and after.
  static const double pairGap = 3;

  /// Width of the little bar in "where the money went".
  static const double moneyBarWidth = 90;

  /// Minimum width of "$1,380 / $1,500".
  static const double moneyAmountMin = 100;

  /// Initials avatar.
  static const double avatar = 40;

  /// Star glyph.
  static const double star = 14;
  static const int starCount = 5;

  /// Rows in the money list.
  static const int moneyRows = 3;

  /// Minimum height of a "who worked" row.
  static const double workerRowMin = 64;

  // ── Form (New project sheet) ──────────────────────────────────────────────

  /// Flex of the cover tile and the before tile (2 : 1).
  static const int coverFlex = 2;
  static const int beforeFlex = 1;

  /// Cover tile aspect (width / height).
  static const double coverAspect = 16 / 10;

  /// Minimum height of the dashed "before photo" tile.
  static const double beforeTileMin = 96;

  /// Height of the Save pill in the sheet header.
  static const double savePill = 36;

  /// Phase number circle in the template list.
  static const double phaseNumber = 22;

  /// Chip row height for link chips.
  static const double linkChip = 34;

  /// Flex of the budget total and cushion columns.
  static const int budgetFlex = 13;
  static const int cushionFlex = 10;

  /// Date picker popup height.
  static const double pickerHeight = 300;

  /// Camera glyph on the dashed tile.
  static const double cameraGlyph = 22;

  /// Dashed border.
  static const double dashLength = 6;
  static const double dashGap = 4;
  static const double dashedStroke = 1.5;
  static const double dashedStrokeThin = 1;

  /// Minimum height of an action-sheet style row.
  static const double sheetRowMin = 56;

  /// Lines of a next-time note when typing.
  static const int notesMinLines = 4;
  static const int nameMaxLength = 80;
  static const int notesMaxLength = 500;
}

/// Colors of the blueprint grid (cobalt hairlines on white).
abstract final class AuroraProjectColors {
  static const Color gridLine = Color(0x1C2540D8);
  static const Color thumbBorder = Color(0x402540D8);
  static const Color dashed = Color(0x38071238);
  static const Color barTrack = AuroraColors.inkTrackOff;
}

/// Text styles of the Projects shell screens.
abstract final class AuroraProjectType {
  static const List<FontFeature> _tabular = [FontFeature.tabularFigures()];

  /// "Reschedule the fence crew", "Plan your first project".
  static TextStyle get title20 => const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        height: 1.15,
        letterSpacing: -0.5,
        color: AuroraColors.ink,
      );

  /// "4 in progress · 1 behind" under the title.
  static TextStyle get subtitle => const TextStyle(
        fontFeatures: _tabular,
        fontSize: 11.5,
        fontWeight: FontWeight.w500,
        height: 1.3,
        color: AuroraColors.inkSecondary,
      );

  /// Project name on a list card.
  static TextStyle get cardTitle => const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        height: 1.25,
        color: AuroraColors.ink,
      );

  /// "9 DAYS BEHIND", "OF $5,400".
  static TextStyle get barStatus => const TextStyle(
        fontFeatures: _tabular,
        fontSize: 9,
        fontWeight: FontWeight.w700,
        height: 1.2,
        letterSpacing: 0.8,
        color: AuroraColors.inkSecondary,
      );

  /// "PHASE 1/4", "$1,100".
  static TextStyle get barLabel => const TextStyle(
        fontFeatures: _tabular,
        fontSize: 10,
        fontWeight: FontWeight.w600,
        height: 1.2,
        letterSpacing: 0.3,
        color: AuroraColors.inkBody,
      );

  /// Finished screen H1.
  static TextStyle get doneTitle => const TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.w800,
        height: 1.1,
        letterSpacing: -0.9,
        color: AuroraColors.ink,
      );

  static TextStyle get bannerTitle => const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w800,
        height: 1.25,
        color: AuroraColors.oliveDeep,
      );

  static TextStyle get bannerBody => const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        height: 1.4,
        color: AuroraColors.olive,
      );

  /// "$2,240", "5 wks", "3 of 3".
  static TextStyle get statValue => const TextStyle(
        fontFeatures: _tabular,
        fontSize: 19,
        fontWeight: FontWeight.w800,
        height: 1.15,
        letterSpacing: -0.5,
        color: AuroraColors.ink,
      );

  /// Row title in the money / worker / link lists.
  static TextStyle get listTitle => const TextStyle(
        fontSize: 14.5,
        fontWeight: FontWeight.w600,
        height: 1.25,
        color: AuroraColors.ink,
      );

  static TextStyle get listAmount => const TextStyle(
        fontFeatures: _tabular,
        fontSize: 13.5,
        fontWeight: FontWeight.w600,
        height: 1.25,
        color: AuroraColors.ink,
      );

  /// Cobalt text link ("Full budget").
  static TextStyle get link => const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        height: 1.2,
        color: AuroraColors.cobalt,
      );

  /// Segmented control label.
  static TextStyle get segment => const TextStyle(
        fontSize: 12.5,
        fontWeight: FontWeight.w600,
        height: 1.2,
        color: AuroraColors.inkSubtle,
      );

  /// Quiet secondary line ("3 more steps across your projects").
  static TextStyle get quietLink => const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        height: 1.3,
        color: AuroraColors.inkSubtle,
      );

  /// Body copy under a title.
  static TextStyle get bodyMuted => const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.5,
        color: AuroraColors.inkSubtle,
      );

  /// Paragraph on the finished screen.
  static TextStyle get paragraph => const TextStyle(
        fontSize: 14.5,
        fontWeight: FontWeight.w400,
        height: 1.5,
        color: AuroraColors.ink,
      );

  /// Initials in an avatar.
  static TextStyle get initials => const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        height: 1.2,
        color: AuroraColors.ink,
      );

  /// Number in the phase template circle.
  static TextStyle get phaseNumber => const TextStyle(
        fontFeatures: _tabular,
        fontSize: 10,
        fontWeight: FontWeight.w800,
        height: 1.2,
        color: AuroraColors.ink,
      );

  /// Drag-to-compare pill.
  static TextStyle get overlayPill => const TextStyle(
        fontSize: 9.5,
        fontWeight: FontWeight.w700,
        height: 1.2,
        letterSpacing: 0.6,
        color: AuroraColors.ink,
      );

  /// Small right-aligned note beside an eyebrow ("EDIT ANY TIME").
  static const TextStyle metaNote = TextStyle(
        fontFeatures: _tabular,
        fontSize: 10,
        fontWeight: FontWeight.w500,
        height: 1.3,
        letterSpacing: 0.3,
        color: AuroraColors.inkSecondary,
      );

  /// Photo pill on the pair tiles (BEFORE / AFTER).
  static TextStyle get pairPill => const TextStyle(
        fontFeatures: _tabular,
        fontSize: 9,
        fontWeight: FontWeight.w700,
        height: 1.2,
        letterSpacing: 0.7,
        color: AuroraColors.ink,
      );
}
