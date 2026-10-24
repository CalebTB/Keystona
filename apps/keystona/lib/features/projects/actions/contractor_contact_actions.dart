import 'package:url_launcher/url_launcher.dart';

import '../../emergency/services/call_launcher.dart';

/// Reaches a contractor: dial and text reuse the Emergency launcher, e-mail
/// opens the mail app. Each returns false when nothing could be opened.
abstract final class ContractorContactActions {
  static Future<bool> call(String phone) => CallLauncher.dial(phone);

  static Future<bool> text(String phone) => CallLauncher.text(phone);

  static Future<bool> email(String address) async {
    final to = address.trim();
    if (to.isEmpty) return false;
    try {
      return await launchUrl(Uri(scheme: 'mailto', path: to));
    } catch (_) {
      return false;
    }
  }
}
