import '../../core/theme/aurora_settings_b.dart';
import 'settings_copy.dart';

/// Password rule for the Profile screen: 0 = too short, 1..4 = weak..strong.
abstract final class PasswordStrength {
  static int score(String password) {
    if (password.length < AuroraSettingsBRules.passwordMin) return 0;
    var s = 1;
    if (RegExp(r'[0-9]').hasMatch(password) ||
        RegExp(r'[^A-Za-z0-9]').hasMatch(password)) {
      s++;
    }
    if (RegExp(r'[a-z]').hasMatch(password) &&
        RegExp(r'[A-Z]').hasMatch(password)) {
      s++;
    }
    if (password.length >= AuroraSettingsBRules.passwordMin + 4) s++;
    return s.clamp(0, AuroraSettingsBRules.strengthMax);
  }

  /// A new password is acceptable from 8 characters.
  static bool isValid(String password) => score(password) > 0;

  static String label(int score) => switch (score) {
    0 => SettingsHubCopy.strengthTooShort,
    1 => SettingsHubCopy.strengthWeak,
    2 => SettingsHubCopy.strengthOkay,
    3 => SettingsHubCopy.strengthGood,
    _ => SettingsHubCopy.strengthStrong,
  };
}
