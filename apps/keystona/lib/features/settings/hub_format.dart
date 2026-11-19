import 'models/account_summary.dart';
import 'settings_copy.dart';
import '../../core/theme/aurora_settings_b.dart';

/// Pure formatting for the Hub rows.
abstract final class HubFormat {
  /// `340 MB`, `1.2 GB`, `12 KB`.
  static String bytes(int bytes) {
    const step = AuroraSettingsBRules.byteStep;
    if (bytes < step) return '$bytes B';
    if (bytes < step * step) return '${(bytes / step).round()} KB';
    if (bytes < step * step * step) {
      return '${(bytes / (step * step)).round()} MB';
    }
    return '${(bytes / (step * step * step)).toStringAsFixed(1)} GB';
  }

  /// `12 docs · 340 MB`.
  static String storage(AccountSummary s) =>
      SettingsCopy.storage(s.documentsCount, bytes(s.documentsBytes));

  /// `Built 1998`, or null when the year is unknown.
  static String? built(int? year) => year == null ? null : 'Built $year';

  /// Value on the Plan row.
  static String plan({required bool isPremium, required bool isTrial}) {
    if (!isPremium) return SettingsHubCopy.rowPlanFree;
    return isTrial
        ? SettingsHubCopy.rowPlanTrial
        : SettingsHubCopy.rowPlanPremium;
  }

  /// First letter of [name], upper case (the fallback name when empty).
  static String initial(String name) {
    final t = name.trim();
    return t.isEmpty ? SettingsHubCopy.youFallback[0] : t[0].toUpperCase();
  }
}
