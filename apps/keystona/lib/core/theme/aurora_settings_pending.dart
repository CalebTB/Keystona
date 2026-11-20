import 'package:flutter/painting.dart';

/// Tokens for the two Settings screens that predate the kit rebuild:
/// Household (kit `06-SettingsHousehold`) and Notifications (kit Sprint 8,
/// `s08-notifications`). Values match what those screens draw today. Delete
/// this file when both screens are rebuilt to the kit.
abstract final class AuroraSettingsPendingSizes {
  /// Household empty-state avatar circle.
  static const double avatar = 56;

  /// Glyph inside [avatar].
  static const double avatarGlyph = 26;

  /// Square dot before a section label.
  static const double sectionDot = 7;

  /// Corner radius of [sectionDot].
  static const BorderRadius sectionDotRadius = BorderRadius.all(
    Radius.circular(2),
  );
}

abstract final class AuroraSettingsPendingColors {
  /// Household avatar fill (cobalt 10%). A tinted fill the kit no longer
  /// uses; it goes when the screen is rebuilt.
  static const Color avatarTint = Color(0x1A2540D8);
}
