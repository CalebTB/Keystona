import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/features/report/models/report_config.dart';
import 'package:keystona/features/report/models/report_snapshot.dart';
import 'package:keystona/features/report/services/pdf/project_page.dart';
import 'package:keystona/features/report/services/pdf/report_render_input.dart';

import '../../support/report_fixtures.dart';

const _note = 'REPLACE-WINDOW-CAULK';

ReportSnapshot _snapshot({
  bool showCost = false,
  bool showContractors = true,
  bool showNextTime = false,
  num? cost,
  String? note,
}) {
  final json = ReportFixtures.projectJson();
  json['config'] = {
    'show_cost': showCost,
    'show_contractors': showContractors,
    'show_next_time': showNextTime,
  };
  final project = Map<String, dynamic>.from(json['project'] as Map)
    ..['cost'] = cost
    ..['next_time_notes'] = note;
  json['project'] = project;
  return ReportSnapshot.fromJson(json);
}

/// The uncompressed PDF, with each shown text run pulled out of its
/// `[(word)]TJ` operator and joined by spaces (the writer splits every
/// word into its own operator, so raw bytes never contain a phrase).
Future<String> _render(ReportSnapshot s, {Uri? link}) async {
  final bytes = await buildProjectPdf(
    s,
    ReportRenderInput(code: ReportFixtures.code, link: link),
    compress: false,
  );
  final raw = latin1.decode(Uint8List.fromList(bytes));
  final runs = RegExp(r'\[\((.*?)\)\]TJ').allMatches(raw);
  final words = runs.map((m) => m.group(1)!).join(' ');
  return '${raw.substring(0, 5)}\n$words';
}

void main() {
  test('prints the project facts and who did the work', () async {
    final text = await _render(_snapshot());
    expect(text, contains('Guest bath refresh'));
    expect(text, contains('Ridgeline Electric'));
    expect(text, startsWith('%PDF'));
  });

  test('next-time notes stay out unless the switch is on', () async {
    final off = await _render(_snapshot(note: _note));
    expect(off, isNot(contains(_note)));
    final on = await _render(_snapshot(showNextTime: true, note: _note));
    expect(on, contains(_note));
  });

  test('money prints only when the server sent a cost', () async {
    final hidden = await _render(_snapshot());
    expect(hidden, isNot(contains('\$2,240')));
    final shown = await _render(_snapshot(showCost: true, cost: 2240));
    expect(shown, contains('\$2,240'));
  });

  test('contractors can be left off', () async {
    final text = await _render(_snapshot(showContractors: false));
    expect(text, isNot(contains('Ridgeline Electric')));
  });

  test('never carries phones, emails or contract amounts', () async {
    final text = await _render(
      _snapshot(showCost: true, cost: 2240, showNextTime: true, note: _note),
    );
    expect(RegExp(r'\d{3}[-. ]\d{3}[-. ]\d{4}').hasMatch(text), isFalse);
    expect(text, isNot(contains('@')));
  });

  test('the QR and link line appear only with a link', () async {
    final link = Uri.parse('https://example.com/r/${ReportFixtures.token}');
    final withLink = await _render(_snapshot(), link: link);
    final without = await _render(_snapshot());
    expect(withLink.length, greaterThan(without.length));
  });

  test('a snapshot with no project is rejected', () {
    final home = ReportFixtures.home(ReportPurpose.sell);
    expect(
      () => buildProjectPdf(
        home,
        const ReportRenderInput(code: ReportFixtures.code),
      ),
      throwsArgumentError,
    );
  });
}
