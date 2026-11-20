import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/features/report/models/report_config.dart';
import 'package:keystona/features/report/models/report_snapshot.dart';
import 'package:keystona/features/report/services/pdf/report_pdf.dart';
import 'package:keystona/features/report/services/pdf/report_pages/report_format.dart';
import 'package:keystona/features/report/services/pdf/report_render_input.dart';
import 'package:keystona/features/report/services/report_link.dart';

import '../../support/report_fixtures.dart';

/// The pdf package writes one `[(word)]TJ` per word, so a phrase never sits
/// in the bytes as a whole. Pull the shown strings out of the (uncompressed)
/// content streams and join them with spaces, so phrase checks are real.
final _shown = RegExp(r'\[\(((?:\\.|[^\\)])*)\)\]TJ');

String _shownText(String raw) => _shown
    .allMatches(raw)
    .map(
      (m) => m.group(1)!.replaceAllMapped(RegExp(r'\\(.)'), (e) => e.group(1)!),
    )
    .join(' ');

/// Uncompressed PDF content as searchable text.
Future<({String text, int pages})> _render(
  ReportSnapshot s, {
  String code = ReportFixtures.code,
  Uri? link,
}) async {
  final out = await renderReport(
    s,
    ReportRenderInput(code: code, link: link),
    compress: false,
  );
  return (text: _shownText(latin1.decode(out.bytes)), pages: out.pages);
}

ReportSnapshot _withExtras(ReportPurpose purpose) {
  final json = ReportFixtures.homeJson(purpose);
  // Things the server never sends but a bug might: none may reach the PDF.
  json['owner_name'] = 'Jane Q Ownerperson';
  json['owner_email'] = 'jane.ownerperson@example.com';
  (json['property'] as Map<String, dynamic>)['purchase_price'] = 412000;
  (json['project'] ??= <String, dynamic>{})['next_time_notes'] =
      'Hire a different tiler next time';
  return ReportSnapshot.fromJson(json);
}

void main() {
  group('report PDF content', () {
    test(
      'never carries serials, policy numbers, owner or private notes',
      () async {
        for (final purpose in ReportPurpose.values) {
          final json = ReportFixtures.homeJson(purpose);
          final snap = _withExtras(purpose);
          final r = await _render(snap);
          expect(
            r.text,
            isNot(contains('SN-AB-7719')),
            reason: '$purpose serial',
          );
          expect(
            r.text,
            isNot(contains('Ownerperson')),
            reason: '$purpose name',
          );
          expect(
            r.text,
            isNot(contains('example.com')),
            reason: '$purpose email',
          );
          expect(
            r.text,
            isNot(contains('different tiler')),
            reason: '$purpose notes',
          );
          expect(r.text, isNot(contains('412,000')), reason: '$purpose price');
          expect(
            r.text,
            isNot(contains('412000')),
            reason: '$purpose price raw',
          );
          expect(json['kind'], 'home');
        }
      },
    );

    test('an unmasked policy number never appears (masked only)', () async {
      final json = ReportFixtures.homeJson(ReportPurpose.me);
      (json['emergency'] as Map<String, dynamic>)['insurance'] = {
        'carrier': 'Summit Mutual',
        'policy_type': 'HO-3',
        'policy': '****4421',
      };
      final r = await _render(ReportSnapshot.fromJson(json));
      expect(r.text, contains('****4421'));
      expect(r.text, isNot(contains('POL-99-4421')));
    });

    test('shows the kit numbers on the cover', () async {
      final r = await _render(ReportFixtures.home(ReportPurpose.sell));
      expect(r.text, contains('86%'));
      expect(r.text, contains('41 of 47'));
      expect(r.text, contains(r'$9,070'));
      expect(r.text, contains('Elm Hollow Ln'));
    });

    test('money none hides every dollar figure from the totals tile', () async {
      final json = ReportFixtures.homeJson(ReportPurpose.sell);
      (json['glance'] as Map<String, dynamic>)['improvements_spent'] = null;
      final r = await _render(ReportSnapshot.fromJson(json));
      expect(r.text, isNot(contains(r'$9,070')));
    });

    test('trust marks: both keys and the per-project words', () async {
      final r = await _render(ReportFixtures.home(ReportPurpose.sell));
      expect(r.text, contains('Documented'));
      expect(r.text, contains('Owner-reported'));
      expect(r.text, contains('DOCUMENTED'));
      expect(r.text, contains('OWNER-REPORTED'));
    });

    test('header and footer carry the report code and page numbers', () async {
      final r = await _render(
        ReportFixtures.home(ReportPurpose.sell),
        link: ReportLink.linkFor(ReportFixtures.token),
      );
      expect(r.text, contains('KS-7HX2Q'));
      expect(r.text, contains('HOME HISTORY REPORT'));
      expect(r.text, contains('1 / 3'));
    });

    test('a file with no published link has no code and no QR note', () async {
      final r = await _render(ReportFixtures.home(ReportPurpose.me), code: '');
      expect(r.text, isNot(contains('KS-')));
    });
  });

  group('report PDF pages', () {
    test('sell: one page per section on', () async {
      final r = await _render(ReportFixtures.home(ReportPurpose.sell));
      expect(r.pages, 3);
    });

    test('insurance adds belongings; me adds log and emergency', () async {
      final ins = await _render(ReportFixtures.home(ReportPurpose.insurance));
      expect(ins.pages, 4);
      final me = await _render(ReportFixtures.home(ReportPurpose.me));
      expect(me.pages, 5);
    });

    test('every section off still yields a valid file', () async {
      final json = ReportFixtures.homeJson(ReportPurpose.sell);
      final cfg = ReportConfig.fromJson(json['config'] as Map<String, dynamic>)
          .copyWith(
            sections: const ReportSections(
              glance: false,
              systems: false,
              improvements: false,
            ),
          );
      json['config'] = cfg.toJson();
      final r = await _render(ReportSnapshot.fromJson(json));
      expect(r.pages, greaterThanOrEqualTo(1));
    });
  });

  group('ReportFormat', () {
    test('money, dates, sizes', () {
      expect(ReportFormat.money(9070), r'$9,070');
      expect(ReportFormat.money(null), isNull);
      expect(ReportFormat.dayLabel(DateTime(2026, 10, 5)), 'Oct 5, 2026');
      expect(ReportFormat.monthYear(DateTime(2026, 6, 1)), 'Jun 2026');
      expect(ReportFormat.fileSize(1258291), '1.2 MB');
      expect(ReportFormat.fileSize(340 * 1024), '340 KB');
    });

    test('file name from the street', () {
      expect(
        ReportFormat.fileName('1428 Elm Hollow Ln'),
        '1428-Elm-Hollow-Ln-Home-History.pdf',
      );
      expect(ReportFormat.fileName(null), 'Home-Home-History.pdf');
    });

    test('safe() maps characters Helvetica lacks', () {
      expect(ReportFormat.safe('A — B • C’s'), "A - B * C's");
    });

    test('property line', () {
      expect(
        ReportFormat.propertyLine(
          city: 'Springfield',
          state: 'AL',
          zip: '35758',
          yearBuilt: 1998,
          squareFeet: 2140,
          bedrooms: 4,
          bathrooms: 2.5,
          climateZone: 4,
        ),
        'Springfield, AL 35758 · built 1998 · 2,140 sq ft · 4 bed / 2.5 bath · climate 4',
      );
    });
  });
}
