import '../../../core/config.dart';

/// Public link and report-code formatting.
abstract final class ReportLink {
  static const String codePrefix = 'KS-';

  /// The link a viewer opens: `<base>/<22-char token>`.
  static Uri linkFor(String token, {String? base}) {
    final root = _trimSlash(base ?? AppConfig.reportBaseUrl);
    return Uri.parse('$root/$token');
  }

  /// Where a buyer checks a report id: `<base>/verify/KS-XXXXX`.
  static Uri verifyUrl(String code, {String? base}) {
    final root = _trimSlash(base ?? AppConfig.reportBaseUrl);
    return Uri.parse('$root/verify/${displayCode(code)}');
  }

  /// `7hx2q` -> `KS-7HX2Q`. Already-prefixed input is normalised.
  static String displayCode(String code) {
    final bare = bareCode(code);
    return '$codePrefix$bare';
  }

  /// `KS-7HX2Q` or `ks 7hx2q` -> `7HX2Q`.
  static String bareCode(String code) {
    final upper = code.toUpperCase().replaceAll(RegExp(r'[\s-]'), '');
    final prefix = codePrefix.replaceAll('-', '');
    return upper.startsWith(prefix) ? upper.substring(prefix.length) : upper;
  }

  /// The URL as shown in the Share field: no scheme, middle-truncated so the
  /// host and the end of the token both stay visible.
  static String displayUrl(Uri link, {int keepStart = 28, int keepEnd = 8}) {
    final text = '${link.host}${link.path}';
    if (text.length <= keepStart + keepEnd + 1) return text;
    return '${text.substring(0, keepStart)}…${text.substring(text.length - keepEnd)}';
  }

  static String _trimSlash(String s) =>
      s.endsWith('/') ? s.substring(0, s.length - 1) : s;
}
