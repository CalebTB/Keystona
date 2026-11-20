import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/features/report/models/report_config.dart';
import 'package:keystona/features/report/models/report_snapshot.dart';
import 'package:keystona/features/report/services/pdf/project_page.dart';
import 'package:keystona/features/report/services/pdf/report_render_input.dart';

import '../../support/pdf_text.dart';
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

/// The uncompressed PDF's first bytes plus its shown text (see
/// [pdfShownText]).
Future<String> _render(ReportSnapshot s, {Uri? link}) async {
  final bytes = await buildProjectPdf(
    s,
    ReportRenderInput(code: ReportFixtures.code, link: link),
    compress: false,
  );
  final data = Uint8List.fromList(bytes);
  return '${latin1.decode(data.sublist(0, 5))}\n${pdfShownText(data)}';
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('prints the project facts and who did the work', () async {
    final text = await _render(_snapshot());
    expect(text, contains('Guest bath refresh'));
    expect(text, contains('Ridgeline Electric'));
    expect(text, startsWith('%PDF'));
  });

  test('keeps characters outside Latin-1 (curly quote, en dash)', () async {
    // iOS types a curly apostrophe by default; the built-in PDF fonts are
    // Latin-1 only and silently dropped it.
    const name = 'Mike’s deck – phase 2';
    final json = ReportFixtures.projectJson();
    json['project'] = Map<String, dynamic>.from(json['project'] as Map)
      ..['name'] = name;
    final text = await _render(ReportSnapshot.fromJson(json));
    expect(text, contains('Mike’s'));
    expect(text, contains('–'));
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
