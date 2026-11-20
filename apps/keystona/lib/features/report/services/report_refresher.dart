import 'dart:convert';

import '../../../core/theme/aurora_report_c.dart';
import '../models/home_report.dart';
import '../models/report_config.dart';
import '../repositories/report_repository.dart';
import 'report_fingerprint.dart';
import 'report_publisher.dart';
import 'report_refresh_store.dart';

enum RefreshOutcome { skipped, throttled, unchanged, republished, failed }

/// D3: a "Stays up to date" report is republished by the app. Call
/// [maybeRefresh] once when the app opens (never from `build()`): at most every
/// six hours it rebuilds the snapshot, compares its fingerprint with the last
/// published one, and republishes (re-render + attach) only if it changed.
class ReportRefresher {
  ReportRefresher({
    required this.repository,
    required this.publisher,
    required this.store,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final ReportRepository repository;
  final ReportPublisher publisher;
  final ReportRefreshStore store;
  final DateTime Function() _now;

  Future<RefreshOutcome> maybeRefresh(String propertyId) async {
    final record = await store.read(propertyId);
    if (record == null) return RefreshOutcome.skipped;
    final now = _now();
    if (now.difference(record.checkedAt) < AuroraReportC.refreshEvery) {
      return RefreshOutcome.throttled;
    }
    try {
      final active = await repository.activeForProperty(propertyId);
      if (active == null ||
          !active.isActive(now) ||
          active.mode != ReportMode.live) {
        return RefreshOutcome.skipped;
      }
      // Count this check first so a failure is not retried on every launch.
      await store.write(
        propertyId,
        RefreshRecord(
          checkedAt: now,
          fingerprint: record.fingerprint,
          configJson: record.configJson,
          mode: record.mode,
          expiry: record.expiry,
          closingDate: record.closingDate,
        ),
      );
      final config = ReportConfig.fromJson(
        jsonDecode(record.configJson) as Map<String, dynamic>,
      );
      final snapshot = await repository.build(propertyId, config);
      if (ReportFingerprint.of(snapshot) == record.fingerprint) {
        return RefreshOutcome.unchanged;
      }
      await publisher.publish(
        propertyId: propertyId,
        config: config,
        mode: ReportMode.live,
        expiry: active.expiry,
        closingDate: active.closingDate,
      );
      return RefreshOutcome.republished;
    } on Object {
      // Premium lapsed, offline, anything: the old link keeps working.
      return RefreshOutcome.failed;
    }
  }
}
