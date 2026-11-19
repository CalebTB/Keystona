import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/features/settings/models/data_export_request.dart';
import 'package:keystona/features/settings/services/export_formatters.dart';
import 'package:keystona/features/settings/services/tasks_csv.dart';

void main() {
  group('TasksCsv.escape', () {
    test('plain text stays plain', () {
      expect(TasksCsv.escape('Change filter'), 'Change filter');
    });

    test('commas, quotes and line breaks are quoted, quotes doubled', () {
      expect(TasksCsv.escape('a, b'), '"a, b"');
      expect(TasksCsv.escape('say "hi"'), '"say ""hi"""');
      expect(TasksCsv.escape('one\ntwo'), '"one\ntwo"');
      expect(TasksCsv.escape('one\r\ntwo'), '"one\r\ntwo"');
    });

    test('a leading formula character is defused', () {
      expect(TasksCsv.escape('=SUM(A1)'), "'=SUM(A1)");
      expect(TasksCsv.escape('@cmd'), "'@cmd");
      expect(TasksCsv.escape('-5'), "'-5");
    });
  });

  group('TasksCsv.build', () {
    test('header, one row per completion, CRLF line ends, BOM', () {
      final csv = TasksCsv.build([
        CompletedTaskRow(
          completedDate: DateTime(2026, 3, 9),
          taskName: 'Gutters, front',
          completedBy: 'contractor',
          contractor: 'Ana, Roofing Co',
          serviceCost: 120,
          materialsCost: 12.5,
          minutes: 90,
          notes: 'Said "all clear"',
        ),
        CompletedTaskRow(
          completedDate: DateTime(2026, 1, 2),
          taskName: 'Smoke alarms',
          completedBy: 'diy',
        ),
      ]);
      final lines = csv.split('\r\n');
      expect(
        lines.first,
        '﻿Date,Task,Done by,Contractor,Service cost,'
        'Materials cost,Minutes,Notes',
      );
      expect(
        lines[1],
        '2026-03-09,"Gutters, front",Contractor,"Ana, Roofing Co",120.00,'
        '12.50,90,"Said ""all clear"""',
      );
      expect(lines[2], '2026-01-02,Smoke alarms,DIY,,,,,');
      expect(lines.last, isEmpty);
      expect(lines, hasLength(4));
    });
  });

  group('ExportFormatters', () {
    test('bytes and money', () {
      expect(ExportFormatters.bytes(340 * 1024 * 1024), '340 MB');
      expect(ExportFormatters.bytes(512), '512 B');
      expect(ExportFormatters.compactMoney(27000), r'$27K');
      expect(ExportFormatters.compactMoney(850), r'$850');
    });

    test('the email is due two days after the request', () {
      // Monday Oct 5 2026.
      expect(ExportFormatters.emailWeekday(DateTime(2026, 10, 5)), 'Wednesday');
      expect(ExportFormatters.monthDay(DateTime(2026, 11, 4)), 'Nov 4');
    });

    test('request line follows status and the 24 hour cooldown', () {
      final now = DateTime(2026, 10, 5, 12);
      DataExportRequest req(ExportStatus s, Duration age) => DataExportRequest(
        id: 'x',
        status: s,
        kind: ExportKind.full,
        requestedAt: now.subtract(age),
      );
      const hour = Duration(hours: 1);
      expect(ExportFormatters.lineFor(null, now), ExportRequestLine.none);
      expect(
        ExportFormatters.lineFor(req(ExportStatus.requested, hour), now),
        ExportRequestLine.requested,
      );
      expect(
        ExportFormatters.lineFor(req(ExportStatus.ready, hour), now),
        ExportRequestLine.ready,
      );
      expect(
        ExportFormatters.lineFor(req(ExportStatus.sent, hour), now),
        ExportRequestLine.sent,
      );
      expect(
        ExportFormatters.lineFor(req(ExportStatus.sent, hour * 25), now),
        ExportRequestLine.none,
      );
      expect(
        ExportFormatters.lineFor(req(ExportStatus.failed, hour), now),
        ExportRequestLine.none,
      );
    });
  });
}
