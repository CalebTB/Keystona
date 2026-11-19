/// Settings foundation tokens shared by the Settings and Premium tracks. Kit
/// px values are logical px at the 390 pt reference width and are read through
/// `context.aurora` by the widgets. Tracks add their own `aurora_settings_b/c`.
abstract final class AuroraSettingsASizes {
  /// Outlined icon tile at the left of a Settings row, and its glyph.
  static const double rowTile = 44;
  static const double rowGlyph = 20;

  /// Initial avatar on the Hub account card and the Profile screen.
  static const double avatarSmall = 44;
  static const double avatarLarge = 72;

  /// Usage bar (Hub Premium card, Plan "What you're using"): track height.
  static const double usageBar = 6;

  /// Selected help topic tile ring.
  static const double selectedRing = 2;

  /// Warning ring on the delete-account dialog and its glyph.
  static const double warnRing = 64;
  static const double warnGlyph = 28;

  /// Circle behind the mail icon on "Still stuck? Email us".
  static const double contactCircle = 40;
}

/// Share of the free limit where a usage bar turns amber.
abstract final class AuroraSettingsAUsage {
  static const double warnShare = 0.8;
}
