import '../../../../core/theme/aurora_report_d.dart';
import '../../models/report_snapshot.dart';

/// Words and formatting of the one-page project PDF. Pure functions, so the
/// isolate that renders the PDF needs nothing but the snapshot.
abstract final class ProjectPageCopy {
  static const footerLabel = 'PROJECT';
  static const before = 'BEFORE';
  static const after = 'AFTER';
  static const who = 'Done by';
  static const nextTime = 'Next time';

  static const _months = [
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

  /// `Oct 5, 2026`; empty for no date.
  static String date(DateTime? d) =>
      d == null ? '' : '${_months[d.month - 1]} ${d.day}, ${d.year}';

  /// `$2,240` (whole dollars).
  static String money(double v) {
    final whole = v.round().toString();
    final grouped = whole.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => ',',
    );
    return '\$$grouped';
  }

  /// `Springfield, AL`, or null when the snapshot carries neither.
  static String? place(String? city, String? state) {
    final parts = [
      if (city != null && city.isNotEmpty) city,
      if (state != null && state.isNotEmpty) state,
    ];
    return parts.isEmpty ? null : parts.join(', ');
  }

  /// `FINISHED MAY 24, 2026 · SPRINGFIELD, AL`.
  static String eyebrow(ProjectEntry p, String? place) {
    final done = p.finishedOn;
    return [
      if (done != null) 'FINISHED ${date(done).toUpperCase()}',
      ?place?.toUpperCase(),
    ].join(' · ');
  }

  /// The label / value rows under the photos; money only when the server sent
  /// a cost (the "What it cost" switch).
  static List<(String, String)> facts(ReportSnapshot s, ProjectEntry p) {
    final days = p.durationDays;
    return [
      if (p.workType != null) ('Work', _title(p.workType!)),
      if (days != null && days > 0)
        ('Took', days == 1 ? '1 day' : '$days days'),
      if (p.phaseTotal > 0)
        ('Phases', '${p.phaseDone} of ${p.phaseTotal} done'),
      if (p.photoCount > 0) ('Photos', '${p.photoCount}'),
      if (p.cost != null) ('Cost', money(p.cost!)),
    ];
  }

  /// What stands behind the project, in words (the mark carries no meaning
  /// alone).
  static String proof(ProjectEntry p) {
    if (p.docs.ownerReported) return 'Owner-reported';
    final extras = [
      if (p.docs.hasPermit) 'permit',
      if (p.docs.hasWarranty) 'warranty',
    ];
    final base =
        'Documented, ${p.docs.documentedLines} of ${p.docs.paidLines} '
        'paid lines have a receipt';
    return extras.isEmpty ? base : '$base; ${extras.join(' and ')} on file';
  }

  /// Cuts a long note at [AuroraReportD.pdfNotesMaxChars].
  static String clip(String text) {
    final t = text.trim();
    return t.length <= AuroraReportD.pdfNotesMaxChars
        ? t
        : '${t.substring(0, AuroraReportD.pdfNotesMaxChars)}...';
  }

  static String _title(String raw) {
    final words = raw.replaceAll('_', ' ');
    return words.isEmpty ? words : words[0].toUpperCase() + words.substring(1);
  }
}
