import 'package:flutter/material.dart';

import 'aurora_colors.dart';

/// Sprint 5 Track C (contractors, documents, notes) sizes, in logical px at
/// the 390 pt reference width. Read through `context.aurora`; use as minimums.
abstract final class AuroraPeopleSizes {
  /// Gap between the blocks of a screen.
  static const double sectionGap = 20;

  /// Bottom padding under the last block.
  static const double bottomPad = 28;

  /// Thickness of the payment / paid-in-full bar.
  static const double barHeight = 6;

  /// Initials avatar in a contractor row.
  static const double rowAvatar = 46;

  /// Initials avatar on the contractor detail.
  static const double heroAvatar = 58;

  /// Minimum height of a contractor row.
  static const double contractorRowMin = 84;

  /// Share of a contractor row the payment bar takes.
  static const double barFraction = 0.5;

  /// Widest share of a missing-item row its action pill may take, so the
  /// title keeps room at large text sizes.
  static const double actionMaxFraction = 0.45;

  /// Flex of the primary and the secondary payment action side by side.
  static const int primaryActionFlex = 3;
  static const int secondaryActionFlex = 2;

  /// Star in the rating card.
  static const double star = 34;

  /// Share of the star the lime fill takes inside its olive outline.
  static const double starInner = 0.74;

  /// Call / Text / Email buttons.
  static const double actionHeight = 64;

  /// Round mark in front of a payment row.
  static const double payMark = 24;

  /// Minimum height of a payment row.
  static const double payRowMin = 56;

  /// Minimum height of a key / value row.
  static const double keyRowMin = 50;

  /// Minimum height of a paperwork row.
  static const double paperworkRowMin = 60;

  /// Left accent rule on a decided / follow-up note.
  static const double noteAccent = 3;

  /// Photo thumbnail on a note.
  static const double noteThumb = 56;

  /// Minimum height of the note composer text area.
  static const double composerField = 56;

  /// Square icon block on a document row.
  static const double docIcon = 44;

  /// Icon block in the Link documents sheet.
  static const double linkIcon = 38;

  /// Checkbox in the Link documents sheet.
  static const double checkbox = 24;

  /// Minimum height of a Link documents row.
  static const double linkRowMin = 64;

  /// Minimum height of a document row.
  static const double docRowMin = 66;

  /// Minimum height of a missing-paperwork row.
  static const double missingRowMin = 62;

  /// Width of an expanding label next to a trailing action.
  static const double actionGap = 12;

  /// Skeleton line heights.
  static const double skeletonTitle = 26;
  static const double skeletonLine = 14;
  static const double skeletonMeta = 12;
  static const double skeletonCard = 120;

  /// Skeleton card counts.
  static const int skeletonRows = 3;

  /// Share of the text column a skeleton line takes.
  static const double skeletonTitleFraction = 0.55;
  static const double skeletonMetaFraction = 0.4;

  /// Width of a pill that hugs a "Mark balance paid" style row (flex).
  static const int primaryFlex = 3;
  static const int secondaryFlex = 2;

  /// Notes shown on a contractor's page.
  static const int detailNotes = 2;

  /// Lines the composer field opens at.
  static const int composerMinLines = 2;

  /// Most lines the composer field grows to.
  static const int composerLines = 6;

  /// Lines of the note editor's text area.
  static const int editorLines = 6;

  /// Maximum lines of an unexpanded note body.
  static const int noteBodyLines = 2;

  /// Dashed border segment lengths.
  static const double dashOn = 6;
  static const double dashOff = 4;


  /// Chevron glyph at the end of a row.
  static const double chevron = 18;

  /// Rating labels use this many stars.
  static const int stars = 5;

  /// Most photos queued on a note before posting.
  static const int maxNotePhotos = 6;

  /// Longest note title taken from the first sentence of the composer.
  static const int noteTitleMax = 60;

  /// Most characters in a note body (server limit mirrors Security Guide).
  static const int noteBodyMax = 4000;

  /// Years a date picker reaches back and forward.
  static const int dateYearsBack = 10;
  static const int dateYearsAhead = 5;
}

/// Type styles specific to the contractor, document and note screens.
abstract final class AuroraPeopleType {
  /// 28 / 800 — screen title ("Contractors").
  static TextStyle get pageTitle => const TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.w800,
        height: 1.1,
        letterSpacing: -0.9,
        color: AuroraColors.ink,
      );

  /// 26 / 800 — contractor name on the detail hero.
  static TextStyle get heroTitle => const TextStyle(
        fontSize: 26,
        fontWeight: FontWeight.w800,
        height: 1.15,
        letterSpacing: -0.8,
        color: AuroraColors.ink,
      );

  /// 17 / 700 — contractor row name.
  static TextStyle get rowName => const TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.w700,
        height: 1.2,
        letterSpacing: -0.3,
        color: AuroraColors.ink,
      );

  /// 15 / 700 — money line on a row ("$1,400 of $2,800 paid").
  static TextStyle get moneyLine => const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        height: 1.25,
        color: AuroraColors.ink,
        fontFeatures: [FontFeature.tabularFigures()],
      );

  /// 34 / 800 — the big paid amount on the contractor card.
  static TextStyle get bigAmount => const TextStyle(
        fontSize: 34,
        fontWeight: FontWeight.w800,
        height: 1.05,
        letterSpacing: -1,
        color: AuroraColors.ink,
        fontFeatures: [FontFeature.tabularFigures()],
      );

  /// 16 / 700 — note title, card question, document name.
  static TextStyle get cardTitle => const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        height: 1.25,
        letterSpacing: -0.2,
        color: AuroraColors.ink,
      );

  /// 15 / 600 — payment and paperwork row title.
  static TextStyle get itemTitle => const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        height: 1.25,
        color: AuroraColors.ink,
      );

  /// 15 / 500 — key / value row value.
  static TextStyle get keyValue => const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w500,
        height: 1.25,
        color: AuroraColors.ink,
      );

  /// 15 / 500 — top bar action ("Edit", "All notes").
  static TextStyle get barAction => const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        height: 1.2,
        color: AuroraColors.ink,
      );

  /// 14 / 400 — note body.
  static TextStyle get noteBody => const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.45,
        color: AuroraColors.inkBody,
      );

  /// 15 / 700 — initials in a row avatar.
  static TextStyle get initials => const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w800,
        height: 1.1,
        color: AuroraColors.ink,
      );

  /// 20 / 800 — initials on the hero avatar.
  static TextStyle get heroInitials => const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w800,
        height: 1.1,
        color: AuroraColors.ink,
      );
}
