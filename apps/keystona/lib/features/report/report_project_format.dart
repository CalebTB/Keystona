import 'package:intl/intl.dart';

import 'models/report_project_choices.dart';
import 'report_builder_copy.dart';

/// Pure text for a project card (mono lines of the kit's ReportProjects).
abstract final class ReportProjectFormat {
  /// Days at which the duration switches to weeks.
  static const int weeksFromDays = 14;

  /// Days per week.
  static const int daysPerWeek = 7;

  /// `JUN 2026`, or `APR–MAY 2026` when it spans two months. Null with no dates.
  static String? when(DateTime? start, DateTime? end) {
    final to = end ?? start;
    if (to == null) return null;
    final from = start ?? to;
    final year = DateFormat('y').format(to);
    final a = DateFormat('MMM').format(from).toUpperCase();
    final b = DateFormat('MMM').format(to).toUpperCase();
    if (from.year != to.year) return '$a ${from.year}–$b $year';
    return a == b ? '$a $year' : '$a–$b $year';
  }

  /// `1 DAY`, `2 DAYS`, `5 WEEKS`.
  static String? duration(int? days) {
    if (days == null || days < 1) return null;
    if (days < weeksFromDays) return days == 1 ? '1 DAY' : '$days DAYS';
    return '${(days / daysPerWeek).round()} WEEKS';
  }

  /// `JUN 2026 · 2 DAYS · 6 PHOTOS`.
  static String meta(ReportProjectCandidate p) => [
    ?when(p.startedOn, p.finishedOn),
    ?duration(p.durationDays),
    p.photoCount == 0
        ? ReportBuilderCopy.noPhotos
        : ReportBuilderCopy.photos(p.photoCount),
  ].join(' · ');

  /// `3 OF 3 DOCUMENTED · PERMIT + WARRANTY`; null for an owner-reported job.
  static String? documented(ReportProjectCandidate p) {
    if (p.ownerReported || p.paidLines == 0) return null;
    final tags = switch ((p.hasPermit, p.hasWarranty)) {
      (true, true) => ReportBuilderCopy.permitWarranty,
      (true, false) => ReportBuilderCopy.permit,
      (false, true) => ReportBuilderCopy.warranty,
      _ => null,
    };
    final base = ReportBuilderCopy.documentedCount(
      p.documentedLines,
      p.paidLines,
    );
    return tags == null ? base : '$base · $tags';
  }
}
