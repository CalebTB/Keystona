/// One finished task as it appears in the exported spreadsheet.
class CompletedTaskRow {
  const CompletedTaskRow({
    required this.completedDate,
    required this.taskName,
    required this.completedBy,
    this.contractor,
    this.serviceCost,
    this.materialsCost,
    this.minutes,
    this.notes,
  });

  final DateTime completedDate;
  final String taskName;

  /// `diy` or `contractor`.
  final String completedBy;
  final String? contractor;
  final double? serviceCost;
  final double? materialsCost;
  final int? minutes;
  final String? notes;
}

/// Builds the "Tasks you've done" spreadsheet on the device. Pure Dart.
abstract final class TasksCsv {
  static const List<String> header = [
    'Date',
    'Task',
    'Done by',
    'Contractor',
    'Service cost',
    'Materials cost',
    'Minutes',
    'Notes',
  ];

  /// Lets Excel read the file as UTF-8.
  static const String _bom = '﻿';
  static const String _lineEnd = '\r\n';

  /// Characters a spreadsheet would run as a formula at the start of a cell.
  static const String _formulaStarts = '=+-@\t\r';

  static String build(List<CompletedTaskRow> rows) {
    final out = StringBuffer(_bom)
      ..write(header.map(escape).join(','))
      ..write(_lineEnd);
    for (final r in rows) {
      out
        ..write(
          [
            date(r.completedDate),
            r.taskName,
            r.completedBy == 'contractor' ? 'Contractor' : 'DIY',
            r.contractor ?? '',
            money(r.serviceCost),
            money(r.materialsCost),
            r.minutes?.toString() ?? '',
            r.notes ?? '',
          ].map(escape).join(','),
        )
        ..write(_lineEnd);
    }
    return out.toString();
  }

  /// Quotes a cell that holds a comma, quote or line break (doubling quotes)
  /// and defuses a leading formula character.
  static String escape(String value) {
    var v = value;
    if (v.isNotEmpty && _formulaStarts.contains(v[0])) v = "'$v";
    final needsQuotes =
        v.contains(',') ||
        v.contains('"') ||
        v.contains('\n') ||
        v.contains('\r');
    return needsQuotes ? '"${v.replaceAll('"', '""')}"' : v;
  }

  /// `YYYY-MM-DD`.
  static String date(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  static String money(double? value) =>
      value == null ? '' : value.toStringAsFixed(2);
}
