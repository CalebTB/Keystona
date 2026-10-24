import 'package:flutter/material.dart';

/// Aurora kit tokens for the Projects photo screens (ProjectPhotos,
/// PhotoCompare, PairMaker, PairAlign, PhotoViewer). Logical px at the 390 pt
/// reference width; widgets read them through `context.aurora`.
abstract final class AuroraPhotosSizes {
  /// Columns of the grid, the pair picker, the timeline and the panel.
  static const int gridColumns = 3;
  static const int pickerColumns = 4;
  static const int timelineColumns = 4;
  static const int panelColumns = 3;

  /// Tiles in the mosaic of the detail panel and in a grid section before
  /// the "+N MORE" tile.
  static const int panelTiles = 6;
  static const int gridTilesPerSection = 8;

  /// Gaps between tiles.
  static const double tileGap = 4;
  static const double panelGap = 6;

  /// Section header dot and timeline dot.
  static const double sectionDot = 7;
  static const double timelineDot = 12;
  static const double railWidth = 1;
  static const double railInset = 5.5;

  /// Pill padding: vertical on tiles and cards, and the roomier large pill.
  static const double pillPadV = 2;
  static const double pillPadVLarge = 3;
  static const double pillPadHLarge = 9;

  /// Selection ring on a picker tile.
  static const double ringWidth = 2.5;

  /// Tag pill parts.
  static const double tagDot = 6;
  static const double tagCheck = 9;
  static const double tagInset = 5;
  static const double tagInsetLarge = 8;

  /// Pair card two-up: width / height.
  static const double pairAspect = 1.6;

  /// Pair slot: width / height.
  static const double slotAspect = 4 / 3;

  /// Line-up preview: width / height.
  static const double previewAspect = 1.2;

  /// Compare image: width / height (it grows to fill the free height).
  static const double compareAspect = 0.75;

  /// The compare image is at most this share of the screen height.
  static const double compareMaxHeightFraction = 0.62;

  /// Divider line, knobs and handle.
  static const double lineWidth = 3;
  static const double knob = 48;
  static const double knobSmall = 40;
  static const double knobIcon = 22;
  static const double handleKnob = 30;
  static const double handleIcon = 16;

  /// Camera glyph on the pending pair and the "take after now" circle.
  static const double cameraGlyph = 22;
  static const double takeCircle = 38;

  /// Viewer thumbnail and round chrome button.
  static const double viewerThumb = 56;
  static const double viewerButton = 44;

  /// Dots between pairs on the compare screen.
  static const double pagerDot = 6;

  /// Dashed borders.
  static const double dashLength = 6;
  static const double dashGap = 4;

  /// Keyboard step of the slider (fraction of width).
  static const double keyStep = 0.05;

  /// Label fade thresholds on the slider (fraction of width).
  static const double labelHideLow = 0.32;
  static const double labelHideHigh = 0.68;

  /// Hint thresholds ("ALL AFTER" / "ALL BEFORE").
  static const double hintLow = 0.08;
  static const double hintHigh = 0.92;

  /// Fade slider range and start.
  static const double fadeMax = 100;
  static const double fadeStart = 50;

  /// Fade-mode label dim thresholds (percent).
  static const double fadeDimHigh = 70;
  static const double fadeDimLow = 30;

  /// Longest pair name.
  static const int nameMax = 40;

  /// Longest photo caption.
  static const int captionMax = 120;

  /// Blur of the divider knob shadow.
  static const double knobBlur = 8;

  /// Fling speed (px/s) that closes the viewer with a swipe down.
  static const double closeVelocity = 700;

  /// Zoom limits of the viewer.
  static const double maxZoom = 4;

  /// Half of a gap (centering nudges).
  static const double half = 0.5;

  /// Skeleton: sections and tiles per section.
  static const int skeletonSections = 2;
  static const int skeletonTiles = 6;
}

abstract final class AuroraPhotosOpacity {
  /// A photo that cannot be picked as the after (taken too early).
  static const double tooEarly = 0.28;

  /// Unselected viewer thumbnails.
  static const double viewerThumb = 0.55;

  /// Fade-mode label that is mostly covered.
  static const double labelDim = 0.3;

  /// Disabled prev/next chevron on the compare screen.
  static const double chevronOff = 0.25;
}

abstract final class AuroraPhotosDurations {
  /// Label fade while dragging the slider.
  static const Duration label = Duration(milliseconds: 150);
}

abstract final class AuroraPhotosColors {
  static const Color tagBorder = Color(0x47071238);
  static const Color tagText = Color(0xBF071238);
  static const Color datePillText = Color(0x99071238);
  static const Color dashed = Color(0x38071238);
  static const Color dashedStrong = Color(0x4D071238);
  static const Color dashedText = Color(0xA6071238);
  static const Color handleRing = Color(0x26071238);
  static const Color railLine = Color(0x2E071238);
  static const Color hollowDot = Color(0x59071238);
  static const Color stepIdleText = Color(0x66071238);
  static const Color tabIdleText = Color(0xA6071238);

  /// Photo ground while it loads (hairline fill, no tint).
  static const Color placeholder = Color(0x14071238);

  /// Shadow under the divider knob.
  static const Color knobShadow = Color(0x59071238);

  // Full-screen dark viewers (PhotoViewer, PhotoCompare): the kit's black
  // and white on a media surface.
  static const Color viewerBackdrop = Color(0xFF000000);
  static const Color viewerChrome = Color(0x24FFFFFF);
  static const Color viewerGradient = Color(0xD9000000);
  static const Color viewerGradientTop = Color(0xB3000000);
  static const Color onViewer = Color(0xFFFFFFFF);
  static const Color onViewerDim = Color(0xA6FFFFFF);
  static const Color onViewerHint = Color(0x80FFFFFF);
  static const Color viewerRule = Color(0x33FFFFFF);
  static const Color viewerOutline = Color(0x59FFFFFF);
  static const Color viewerDelete = Color(0xFFFF8AA1);
  static const Color viewerClear = Color(0x00000000);
}

abstract final class AuroraPhotosType {
  static const List<FontFeature> _tab = [FontFeature.tabularFigures()];

  /// Tag pill on a tile (8.5 / 700).
  static TextStyle get tagTile => const TextStyle(
        fontSize: 8.5,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.7,
        fontFeatures: _tab,
      );

  /// Tag pill on a pair card and slot (9 / 700).
  static TextStyle get tagCard => const TextStyle(
        fontSize: 9,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.7,
        fontFeatures: _tab,
      );

  /// Tag pill on the full compare image (10 / 700).
  static TextStyle get tagLarge => const TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.7,
        fontFeatures: _tab,
      );

  /// Date pill on a tile (8.5 / 700).
  static TextStyle get date => const TextStyle(
        fontSize: 8.5,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.6,
        fontFeatures: _tab,
      );

  /// Date on a picker tile (8 / 700).
  static TextStyle get dateSmall => const TextStyle(
        fontSize: 8,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.5,
        fontFeatures: _tab,
      );

  /// "SAME SPOT?" pill.
  static TextStyle get sameSpot => const TextStyle(
        fontSize: 7.5,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.5,
      );

  /// Screen title "Photos" (28 / 800).
  static TextStyle get title => const TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.w800,
        height: 1.1,
        letterSpacing: -0.9,
      );

  /// Gap text on the compare screen (26 / 800) and the line-up step (24).
  static TextStyle get gapLarge => const TextStyle(
        fontSize: 26,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.8,
      );
  static TextStyle get gap => const TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.7,
      );

  /// "+2" on the more tile.
  static TextStyle get moreCount => const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w800,
        fontFeatures: _tab,
      );

  /// Step label (BEFORE / AFTER / LINE UP).
  static TextStyle get step => const TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w700,
        letterSpacing: 1,
      );

  /// Timeline date line and compare hint.
  static TextStyle get dayDate => const TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w700,
        letterSpacing: 1,
        fontFeatures: _tab,
      );

  /// Compare meta line (10 / 600).
  static TextStyle get compareMeta => const TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.6,
        height: 1.5,
        fontFeatures: _tab,
      );

  /// Viewer action label (12 / 600).
  static TextStyle get viewerAction => const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
      );

  /// Viewer caption (18 / 700).
  static TextStyle get viewerCaption => const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w700,
      );

  /// Viewer position "2 OF 4" (12 / 700).
  static TextStyle get viewerCount => const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.8,
        fontFeatures: _tab,
      );

  /// Viewer meta (10 / 600).
  static TextStyle get viewerMeta => const TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.4,
        fontFeatures: _tab,
      );
}
