import 'report_snapshot.dart';

/// A finished project the owner can put in the report (one card of the
/// project picker). Built from the server's project entry, so the documented
/// counts follow the same rules as the report itself (D13).
class ReportProjectCandidate {
  const ReportProjectCandidate({
    required this.id,
    required this.name,
    this.cost,
    this.startedOn,
    this.finishedOn,
    this.durationDays,
    this.photoCount = 0,
    this.paidLines = 0,
    this.documentedLines = 0,
    this.hasPermit = false,
    this.hasWarranty = false,
    this.ownerReported = true,
    this.hasContractors = false,
  });

  factory ReportProjectCandidate.fromEntry(ProjectEntry e) =>
      ReportProjectCandidate(
        id: e.id,
        name: e.name,
        cost: e.cost,
        startedOn: e.startedOn,
        finishedOn: e.finishedOn,
        durationDays: e.durationDays,
        photoCount: e.photoCount,
        paidLines: e.docs.paidLines,
        documentedLines: e.docs.documentedLines,
        hasPermit: e.docs.hasPermit,
        hasWarranty: e.docs.hasWarranty,
        ownerReported: e.docs.ownerReported,
        hasContractors: e.contractors.isNotEmpty,
      );

  final String id;
  final String name;
  final double? cost;
  final DateTime? startedOn;
  final DateTime? finishedOn;
  final int? durationDays;
  final int photoCount;
  final int paidLines;
  final int documentedLines;
  final bool hasPermit;
  final bool hasWarranty;
  final bool ownerReported;
  final bool hasContractors;

  /// Owner-reported DIY jobs start unchecked (D13): they pad a report.
  bool get checkedByDefault => !(ownerReported && !hasContractors);
}

/// A project that is not finished yet (the "Still going" card).
class ReportStillGoing {
  const ReportStillGoing({required this.name, this.phase, this.phaseTotal = 0});

  final String name;

  /// 1-based current phase, when known.
  final int? phase;
  final int phaseTotal;
}

/// What the picker offers: finished projects (newest first) and the ones
/// still going. Cancelled projects never appear.
class ReportProjectChoices {
  const ReportProjectChoices({
    this.finished = const [],
    this.stillGoing = const [],
  });

  final List<ReportProjectCandidate> finished;
  final List<ReportStillGoing> stillGoing;

  /// Ids checked when the owner has not chosen yet.
  List<String> get defaultIds => [
    for (final p in finished)
      if (p.checkedByDefault) p.id,
  ];
}

/// The picker's working choice, applied to the draft only on Done.
class ReportProjectSelection {
  const ReportProjectSelection({required this.ids, required this.inProgress});

  final Set<String> ids;
  final bool inProgress;

  ReportProjectSelection toggled(String id) => ReportProjectSelection(
    ids: ids.contains(id) ? ({...ids}..remove(id)) : {...ids, id},
    inProgress: inProgress,
  );

  ReportProjectSelection withInProgress(bool value) =>
      ReportProjectSelection(ids: ids, inProgress: value);
}
