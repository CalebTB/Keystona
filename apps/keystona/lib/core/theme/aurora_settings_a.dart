/// Settings foundation tokens shared by the Settings and Premium tracks. Kit
/// px values are logical px at the 390 pt reference width and are read through
/// `context.aurora` by the widgets. Tracks add their own `aurora_settings_b/c`.
abstract final class AuroraSettingsASizes {
  static const double avatarLarge = 72;

  /// Usage bar (Hub Premium card, Plan "What you're using"): track height.
  static const double usageBar = 6;

  /// Selected help topic tile ring.
  static const double selectedRing = 2;

  /// Circle behind the mail icon on "Still stuck? Email us".
  static const double contactCircle = 40;
}
