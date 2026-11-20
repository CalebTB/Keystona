/// Aurora Design System v2.0 — spacing constants.
///
/// NOTE: this is NOT a 4px grid. The scale steps 4, 6, 8, 10, 12, 14, 16, 20, 24, 32.
/// Values 6, 10 and 14 are legitimate tokens (space2/space4/space6) — do not "snap" them
/// to multiples of 4. The kit (`design/source/*.dc.html`) uses all of them.
abstract final class AuroraSpacing {
  /// 4px — icon-to-text gaps inside chips.
  static const double space1 = 4;

  /// 6px — tight inline gaps, chip-to-chip.
  static const double space2 = 6;

  /// 8px — standard inline gaps.
  static const double space3 = 8;

  /// 10px — card padding (compact).
  static const double space4 = 10;

  /// 12px — section gaps, card padding (standard).
  static const double space5 = 12;

  /// 14px — card padding (comfortable).
  static const double space6 = 14;

  /// 16px — section bottom margins, screen horizontal padding.
  static const double space7 = 16;

  /// 20px — large section gaps.
  static const double space8 = 20;

  /// 24px — hero-to-content gaps, screen bottom padding.
  static const double space9 = 24;

  /// 32px — screen-level breathing room.
  static const double space10 = 32;

  /// 26px — gap between form sections.
  static const double formSection = 26;

  /// 18px — horizontal padding of a full-size pill button.
  static const double pillH = 18;

  /// 14px — horizontal padding of a compact pill (sheet Save).
  static const double pillHCompact = 14;

  /// 16px — screen horizontal edge padding.
  static const double screenPadH = 16;

  /// 12px — screen top padding.
  static const double screenPadTop = 12;

  /// 24px — screen bottom padding (above tab bar).
  static const double screenPadBottom = 24;
}
