import 'package:url_launcher/url_launcher.dart';

/// Phone actions for Emergency. `tel:` and `sms:` work offline.
abstract final class CallLauncher {
  /// The emergency number. Never depends on data.
  static const emergencyNumber = '911';

  /// Label for the red "Call 911" control.
  static const call911Label = 'Call 911';

  /// Keeps digits and a leading `+`.
  static String sanitize(String phone) {
    final trimmed = phone.trim();
    final digits = trimmed.replaceAll(RegExp(r'[^0-9]'), '');
    return trimmed.startsWith('+') ? '+$digits' : digits;
  }

  /// Opens the dialer. False when [phone] has no digits or cannot launch.
  static Future<bool> dial(String phone) => _launch('tel', phone);

  /// Opens the messages app.
  static Future<bool> text(String phone) => _launch('sms', phone);

  static Future<bool> call911() => dial(emergencyNumber);

  static Future<bool> _launch(String scheme, String phone) async {
    final number = sanitize(phone);
    if (number.replaceAll('+', '').isEmpty) return false;
    try {
      return await launchUrl(Uri(scheme: scheme, path: number));
    } catch (_) {
      return false;
    }
  }
}
