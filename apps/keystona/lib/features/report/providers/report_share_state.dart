import '../models/home_report.dart';

/// The three ways to hand the report over.
enum ShareWay { link, pdf, qr }

/// What the Share sheet shows and edits.
class ReportShareState {
  const ReportShareState({
    required this.way,
    required this.mode,
    required this.expiry,
    this.closingDate,
    this.report,
    this.busy = false,
  });

  final ShareWay way;
  final ReportMode mode;
  final ReportExpiry expiry;
  final DateTime? closingDate;

  /// The active (published, not turned off) report, or null.
  final HomeReport? report;

  /// Publishing or sharing in progress.
  final bool busy;

  ReportShareState copyWith({
    ShareWay? way,
    ReportMode? mode,
    ReportExpiry? expiry,
    DateTime? closingDate,
    HomeReport? report,
    bool clearReport = false,
    bool? busy,
  }) => ReportShareState(
    way: way ?? this.way,
    mode: mode ?? this.mode,
    expiry: expiry ?? this.expiry,
    closingDate: closingDate ?? this.closingDate,
    report: clearReport ? null : (report ?? this.report),
    busy: busy ?? this.busy,
  );
}
