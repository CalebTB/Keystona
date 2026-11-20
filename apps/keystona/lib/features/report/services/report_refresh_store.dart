import 'package:shared_preferences/shared_preferences.dart';

/// What the refresher remembers about a property's live report.
class RefreshRecord {
  const RefreshRecord({
    required this.checkedAt,
    required this.fingerprint,
    required this.configJson,
    this.mode = 'live',
    this.expiry = 'days30',
    this.closingDate,
  });

  final DateTime checkedAt;
  final String fingerprint;

  /// The config the owner published with, as JSON text.
  final String configJson;
  final String mode;
  final String expiry;
  final String? closingDate;
}

/// Device-local memory for [ReportRefresher] (no report content is stored,
/// only a hash and the options the owner chose).
abstract interface class ReportRefreshStore {
  Future<RefreshRecord?> read(String propertyId);
  Future<void> write(String propertyId, RefreshRecord record);
  Future<void> clear(String propertyId);
}

class PrefsReportRefreshStore implements ReportRefreshStore {
  const PrefsReportRefreshStore();

  static String _k(String propertyId, String field) =>
      'report_refresh.$propertyId.$field';

  @override
  Future<RefreshRecord?> read(String propertyId) async {
    final p = await SharedPreferences.getInstance();
    final at = p.getInt(_k(propertyId, 'at'));
    final fp = p.getString(_k(propertyId, 'fp'));
    final cfg = p.getString(_k(propertyId, 'cfg'));
    if (at == null || fp == null || cfg == null) return null;
    return RefreshRecord(
      checkedAt: DateTime.fromMillisecondsSinceEpoch(at),
      fingerprint: fp,
      configJson: cfg,
      mode: p.getString(_k(propertyId, 'mode')) ?? 'live',
      expiry: p.getString(_k(propertyId, 'exp')) ?? 'days30',
      closingDate: p.getString(_k(propertyId, 'close')),
    );
  }

  @override
  Future<void> write(String propertyId, RefreshRecord r) async {
    final p = await SharedPreferences.getInstance();
    await p.setInt(_k(propertyId, 'at'), r.checkedAt.millisecondsSinceEpoch);
    await p.setString(_k(propertyId, 'fp'), r.fingerprint);
    await p.setString(_k(propertyId, 'cfg'), r.configJson);
    await p.setString(_k(propertyId, 'mode'), r.mode);
    await p.setString(_k(propertyId, 'exp'), r.expiry);
    final close = r.closingDate;
    if (close == null) {
      await p.remove(_k(propertyId, 'close'));
    } else {
      await p.setString(_k(propertyId, 'close'), close);
    }
  }

  @override
  Future<void> clear(String propertyId) async {
    final p = await SharedPreferences.getInstance();
    for (final f in ['at', 'fp', 'cfg', 'mode', 'exp', 'close']) {
      await p.remove(_k(propertyId, f));
    }
  }
}
