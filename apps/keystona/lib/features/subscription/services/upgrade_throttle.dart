import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/theme/aurora_product_rules.dart';

/// Stops the upgrade sheet from nagging: after [maxDismissals] "Not now" taps
/// for one gate, that gate stays quiet for [window] (Error Handling §10.4).
class UpgradeThrottle {
  UpgradeThrottle(this._prefs, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  /// Dismissals of one gate before it is silenced.
  static const int maxDismissals = 3;

  /// How long a silenced gate stays quiet after its last dismissal.
  static const Duration window = AuroraProductRules.upgradeThrottleWindow;

  final SharedPreferences _prefs;
  final DateTime Function() _clock;

  static String _countKey(String gate) => 'upgrade_dismissed_count_$gate';
  static String _atKey(String gate) => 'upgrade_dismissed_at_$gate';

  /// Whether the sheet for [gate] may open now.
  bool allows(String gate) {
    final count = _prefs.getInt(_countKey(gate)) ?? 0;
    final lastMs = _prefs.getInt(_atKey(gate));
    if (count < maxDismissals || lastMs == null) return true;
    final last = DateTime.fromMillisecondsSinceEpoch(lastMs);
    return _clock().difference(last) >= window;
  }

  /// Notes one more "Not now". Once the quiet window has passed the count
  /// starts over.
  Future<void> recordDismissal(String gate) async {
    final lastMs = _prefs.getInt(_atKey(gate));
    var count = _prefs.getInt(_countKey(gate)) ?? 0;
    if (count >= maxDismissals && lastMs != null) {
      final last = DateTime.fromMillisecondsSinceEpoch(lastMs);
      if (_clock().difference(last) >= window) count = 0;
    }
    await _prefs.setInt(_countKey(gate), count + 1);
    await _prefs.setInt(_atKey(gate), _clock().millisecondsSinceEpoch);
  }

  /// Forgets a gate's history (after the user buys).
  Future<void> reset(String gate) async {
    await _prefs.remove(_countKey(gate));
    await _prefs.remove(_atKey(gate));
  }
}
