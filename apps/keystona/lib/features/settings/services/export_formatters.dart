import '../../../core/theme/aurora_settings_c.dart';
import '../models/data_export_request.dart';

/// The state of the "Request a copy" button.
enum ExportRequestLine {
  /// Nothing pending: the button asks.
  none,

  /// Asked and being prepared ("Requested ✓ · check your email Wednesday").
  requested,

  /// Prepared, but no email went out (email is not set up yet).
  ready,

  /// Emailed.
  sent,
}

/// Pure formatting for the Export and Delete screens.
abstract final class ExportFormatters {
  static const List<String> _weekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  static const List<String> _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static const int _kilo = 1024;
  static const int _thousand = 1000;

  /// `340 MB`, `12 KB`, `1.2 GB`.
  static String bytes(int value) {
    if (value < _kilo) return '$value B';
    final kb = value / _kilo;
    if (kb < _kilo) return '${kb.round()} KB';
    final mb = kb / _kilo;
    if (mb < _kilo) return '${mb.round()} MB';
    return '${(mb / _kilo).toStringAsFixed(1)} GB';
  }

  /// `$27K`, `$1.2M`, `$850`.
  static String compactMoney(double value) {
    if (value >= _thousand * _thousand) {
      return '\$${(value / (_thousand * _thousand)).toStringAsFixed(1)}M';
    }
    if (value >= _thousand) return '\$${(value / _thousand).round()}K';
    return '\$${value.round()}';
  }

  /// The weekday the emailed copy is due ("Wednesday").
  static String emailWeekday(DateTime requestedAt) {
    final due = requestedAt.add(AuroraSettingsCLimits.emailWithin);
    return _weekdays[due.weekday - 1];
  }

  /// `Nov 4`.
  static String monthDay(DateTime d) => '${_months[d.month - 1]} ${d.day}';

  /// `1 project`, `5 projects`.
  static String count(int n, String singular) =>
      '$n ${n == 1 ? singular : '${singular}s'}';

  /// What the "Request a copy" card says about the newest request.
  static ExportRequestLine lineFor(DataExportRequest? latest, DateTime now) {
    if (latest == null || latest.status == ExportStatus.failed) {
      return ExportRequestLine.none;
    }
    final settled =
        latest.status == ExportStatus.ready ||
        latest.status == ExportStatus.sent;
    if (settled &&
        now.difference(latest.requestedAt) >=
            AuroraSettingsCLimits.exportCooldown) {
      return ExportRequestLine.none;
    }
    return switch (latest.status) {
      ExportStatus.ready => ExportRequestLine.ready,
      ExportStatus.sent => ExportRequestLine.sent,
      _ => ExportRequestLine.requested,
    };
  }
}
