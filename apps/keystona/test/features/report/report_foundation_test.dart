import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/features/report/models/home_report.dart';
import 'package:keystona/features/report/models/report_config.dart';
import 'package:keystona/features/report/models/report_errors.dart';
import 'package:keystona/features/report/models/report_snapshot.dart';
import 'package:keystona/features/report/services/report_errors.dart';
import 'package:keystona/features/report/services/report_link.dart';
import 'package:keystona/features/report/services/report_presets.dart';

import '../../support/report_fixtures.dart';

void main() {
  group('ReportPresets', () {
    test('section matrix per purpose', () {
      ReportSections s(ReportPurpose p) => ReportPresets.forPurpose(p).sections;
      for (final p in ReportPurpose.values) {
        expect(s(p).glance && s(p).systems && s(p).improvements, isTrue);
      }
      expect(s(ReportPurpose.me).log, isTrue);
      expect(s(ReportPurpose.sell).log, isFalse);
      expect(s(ReportPurpose.insurance).belongings, isTrue);
      expect(s(ReportPurpose.refi).belongings, isFalse);
      expect(s(ReportPurpose.me).emergency, isTrue);
      expect(s(ReportPurpose.insurance).emergency, isFalse);
    });

    test('money and privacy defaults', () {
      ReportConfig c(ReportPurpose p) => ReportPresets.forPurpose(p);
      expect(c(ReportPurpose.sell).money, ReportMoney.totals);
      expect(c(ReportPurpose.insurance).money, ReportMoney.every);
      expect(c(ReportPurpose.refi).money, ReportMoney.totals);
      expect(c(ReportPurpose.me).money, ReportMoney.every);
      expect(c(ReportPurpose.sell).privacy.ownerLabel, isTrue);
      expect(c(ReportPurpose.insurance).privacy.ownerLabel, isFalse);
      expect(c(ReportPurpose.me).privacy.hidePrice, isFalse);
      expect(c(ReportPurpose.me).privacy.maskSerials, isFalse);
      expect(c(ReportPurpose.sell).privacy.hidePrice, isTrue);
      expect(c(ReportPurpose.sell).privacy.maskSerials, isTrue);
    });

    test('switching purpose keeps picked projects', () {
      const base = ReportConfig(projectIds: ['a', 'b'], includeInProgress: true);
      final next = ReportPresets.forPurpose(ReportPurpose.me, base: base);
      expect(next.projectIds, ['a', 'b']);
      expect(next.includeInProgress, isTrue);
    });

    test('page count sums sections and adds the appendix', () {
      final sell = ReportPresets.forPurpose(ReportPurpose.sell);
      expect(ReportPresets.pageCount(sell), 3);
      final me = ReportPresets.forPurpose(ReportPurpose.me);
      expect(ReportPresets.pageCount(me), 1 + 1 + 1 + 2 + 1);
      final appended = sell.copyWith(attachments: ReportAttachments.append);
      expect(ReportPresets.pageCount(appended), 3 + 18);
      expect(ReportPresets.pageCount(appended, documentPages: 5), 8);
      final off = sell.copyWith(
        sections: const ReportSections(
          glance: false,
          systems: false,
          improvements: false,
        ),
      );
      expect(ReportPresets.pageCount(off), 0);
    });

    test('a link is not allowed with Emergency on', () {
      expect(
        ReportPresets.linkAllowed(ReportPresets.forPurpose(ReportPurpose.me)),
        isFalse,
      );
      expect(
        ReportPresets.linkAllowed(ReportPresets.forPurpose(ReportPurpose.sell)),
        isTrue,
      );
    });
  });

  group('config JSON', () {
    test('emits exactly the server whitelist', () {
      final json = ReportPresets.forPurpose(ReportPurpose.sell).toJson();
      expect(json.keys.toSet(), {
        'purpose',
        'sections',
        'money',
        'privacy',
        'attachments',
        'project_ids',
        'include_in_progress',
      });
      expect((json['sections'] as Map).keys.toSet(), {
        'glance',
        'systems',
        'improvements',
        'log',
        'belongings',
        'emergency',
      });
      expect((json['privacy'] as Map).keys.toSet(), {
        'hide_price',
        'owner_label',
        'mask_serials',
        'hide_interior_photos',
      });
      expect(json['purpose'], 'sell');
      expect(json['money'], 'totals');
      expect(json['attachments'], 'list');
    });

    test('round trips', () {
      final c = ReportPresets.forPurpose(
        ReportPurpose.insurance,
      ).copyWith(projectIds: ['x'], attachments: ReportAttachments.zip);
      expect(ReportConfig.fromJson(c.toJson()), c);
    });

    test('project page config keys', () {
      expect(const ProjectPageConfig().toJson(), {
        'show_cost': false,
        'show_contractors': true,
        'show_next_time': false,
      });
    });
  });

  group('ReportSnapshot', () {
    test('parses the home fixture', () {
      final s = ReportFixtures.home(ReportPurpose.sell);
      expect(s.kind, ReportKind.home);
      expect(s.glance!.recordPercent, 86);
      expect(s.glance!.entriesDocumented, 23);
      expect(s.glance!.improvementsSpent, 9070);
      expect(s.systems!.rows, hasLength(5));
      expect(s.improvements, hasLength(3));
      expect(s.improvements!.first.pair!.beforePath, isNotNull);
      expect(s.log, isNull);
      expect(s.emergency, isNull);
      expect(s.property.city, 'Springfield');
      expect(s.generatedOn, DateTime(2026, 10, 5));
    });

    test('a section that is off is null, one that is on is parsed', () {
      final me = ReportFixtures.home(ReportPurpose.me);
      expect(me.log, hasLength(1));
      expect(me.emergency!.insurance!.policy, '••••4421');
      final ins = ReportFixtures.home(ReportPurpose.insurance);
      expect(ins.belongings!.single.items.single.photos, isNotEmpty);
    });

    test('tolerates missing optionals and numbers as ints or doubles', () {
      final s = ReportSnapshot.fromJson({
        'kind': 'home',
        'glance': {'record_percent': 86.0, 'worth_knowing': null},
        'systems': {'rows': [{'name': 'Furnace'}]},
        'improvements': {'items': [{'id': 'p', 'name': 'Deck'}]},
      });
      expect(s.glance!.recordPercent, 86);
      expect(s.glance!.worthKnowing, isEmpty);
      expect(s.systems!.rows.single.upkeepCount, 0);
      expect(s.systems!.appliances.count, 0);
      expect(s.improvements!.single.docs.ownerReported, isTrue);
      expect(s.documents, isNull);
      expect(s.version, 1);
    });

    test('project page', () {
      final s = ReportFixtures.project();
      expect(s.kind, ReportKind.project);
      expect(s.project!.name, 'Guest bath refresh');
      expect(s.projectConfig.showContractors, isTrue);
      expect(s.property.street, isNull);
      expect(ReportFixtures.project(withPair: false).project!.pair, isNull);
    });
  });

  group('HomeReport', () {
    test('parses the publish row', () {
      final r = ReportFixtures.row();
      expect(r.code, '7HX2Q');
      expect(r.linkToken, hasLength(22));
      expect(r.mode, ReportMode.live);
      expect(r.expiry, ReportExpiry.days30);
      expect(r.viewCount, 3);
      expect(r.snapshot, isNull);
    });

    test('active, revoked and expired', () {
      final before = DateTime.utc(2026, 10, 6);
      final after = DateTime.utc(2026, 12, 1);
      final r = ReportFixtures.row();
      expect(r.isActive(before), isTrue);
      expect(r.isActive(after), isFalse);
      final off = ReportFixtures.row(revokedAt: '2026-10-06T00:00:00Z');
      expect(off.isRevoked, isTrue);
      expect(off.isActive(before), isFalse);
    });

    test('a project row', () {
      final r = ReportFixtures.row(kind: 'project');
      expect(r.kind, ReportKind.project);
      expect(r.projectId, ReportFixtures.projectId);
    });
  });

  group('ReportLink', () {
    const base = 'https://x.supabase.co/functions/v1/r';

    test('linkFor appends the token and tolerates a trailing slash', () {
      expect(
        ReportLink.linkFor('TOKEN', base: base).toString(),
        '$base/TOKEN',
      );
      expect(
        ReportLink.linkFor('TOKEN', base: '$base/').toString(),
        '$base/TOKEN',
      );
    });

    test('displayCode and bareCode normalise', () {
      expect(ReportLink.displayCode('7hx2q'), 'KS-7HX2Q');
      expect(ReportLink.displayCode('KS-7HX2Q'), 'KS-7HX2Q');
      expect(ReportLink.bareCode(' ks 7hx2q '), '7HX2Q');
    });

    test('verifyUrl', () {
      expect(
        ReportLink.verifyUrl('7HX2Q', base: base).toString(),
        '$base/verify/KS-7HX2Q',
      );
    });

    test('displayUrl drops the scheme and truncates in the middle', () {
      final uri = ReportLink.linkFor('AbCdEfGhIjKlMnOpQrStUv', base: base);
      final shown = ReportLink.displayUrl(uri);
      expect(shown.startsWith('x.supabase.co'), isTrue);
      expect(shown.contains('…'), isTrue);
      expect(shown.endsWith('OpQrStUv'), isTrue);
      expect(ReportLink.displayUrl(Uri.parse('https://a.co/r/abc')), 'a.co/r/abc');
    });
  });

  group('ReportErrors', () {
    test('maps the SQLSTATEs', () {
      expect(ReportErrors.map('KL301', 'premium_required'),
          isA<ReportPremiumRequiredException>());
      expect(ReportErrors.map('KL302', 'stale_snapshot'),
          isA<ReportStaleSnapshotException>());
      expect(ReportErrors.map('KL303', 'emergency_not_linkable'),
          isA<ReportEmergencyNotLinkableException>());
      expect(ReportErrors.map('P0002', 'not_found'),
          isA<ReportNotFoundException>());
      final invalid = ReportErrors.map('22023', 'invalid_config');
      expect(invalid, isA<ReportInvalidException>());
      expect((invalid! as ReportInvalidException).reason, 'invalid_config');
    });

    test('leaves other errors alone', () {
      expect(ReportErrors.map('42501', 'denied'), isNull);
      expect(ReportErrors.map(null, null), isNull);
    });
  });
}
