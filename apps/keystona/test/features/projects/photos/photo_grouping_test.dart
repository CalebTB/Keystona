import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/features/projects/services/pair_draft.dart';
import 'package:keystona/features/projects/services/photo_format.dart';
import 'package:keystona/features/projects/services/photo_grouping_service.dart';

import 'photos_test_support.dart';

void main() {
  final photos = PhotosHarness.defaultPhotos();
  final start = DateTime(2026, 8, 31);

  test('sections: newest phase first, tones, ranges, empty phase', () {
    final s = PhotoGroupingService.sections(photos, kPhases);
    expect(s.map((e) => e.title), [
      'PAINT & TRIM',
      'TILE & FIXTURES · NOW',
      'PLUMBING ROUGH-IN',
      'DEMO & PREP',
    ]);
    expect(s[0].isEmpty, isTrue);
    expect(s[1].tone, PhotoPhaseTone.now);
    expect(s[1].range, 'OCT 1 – NOW · 2');
    expect(s[3].range, 'AUG 31 – SEP 2 · 2');
    expect(s[2].tone, PhotoPhaseTone.done);
  });

  test('day numbers count from the project start', () {
    expect(PhotoFormat.dayNumber(start, DateTime(2026, 8, 31)), 1);
    expect(PhotoFormat.dayNumber(start, DateTime(2026, 10, 3)), 34);
    expect(PhotoFormat.range(DateTime(2026, 9, 8), DateTime(2026, 9, 19)), 'SEP 8 – 19');
  });

  test('pair rows: gap in days, pending pair, phases line', () {
    final rows = PhotoGroupingService.pairRows(
      pairs: [
        kPair('p1', 'a1', 'c2', name: 'Shower wall'),
        kPair('p2', 'a1', null, name: 'Vanity wall'),
      ],
      photos: photos,
      phases: kPhases,
      start: start,
    );
    expect(rows[0].gapDays, 33);
    expect(rows[0].beforeDay, 1);
    expect(rows[0].afterDay, 34);
    expect(rows[0].meta, 'DEMO & PREP → TILE & FIXTURES');
    expect(rows[1].isPending, isTrue);
    expect(rows[1].meta, 'DEMO & PREP');
  });

  test('timeline days newest first with the journal title or caption', () {
    final days = PhotoGroupingService.days(
      photos: [...photos, kPhoto('c3', DateTime(2026, 10, 3), phase: 'tile', caption: 'Tile done')],
      phases: kPhases,
      pairs: [kPair('p1', 'a1', 'c2')],
      notes: const [],
      start: start,
    );
    expect(days.first.dateLine, 'OCT 3 · DAY 34');
    expect(days.first.note, 'Tile done');
    expect(days.first.meta, 'TILE & FIXTURES · 2 PHOTOS · 1 USED IN PAIRS');
    expect(days.last.dateLine, 'AUG 31 · DAY 1');
  });

  test('the after must be taken after the before', () {
    final before = photos.first; // Aug 31
    expect(PhotoGroupingService.canBeAfter(before, photos[1]), isTrue);
    expect(PhotoGroupingService.canBeAfter(before, kPhoto('x', DateTime(2026, 8, 31))), isFalse);
    expect(PhotoGroupingService.canBeAfter(before, before), isFalse);
  });

  group('PairDraft', () {
    test('Next needs a pick; the name is needed to save', () {
      var d = const PairDraft();
      expect(d.canGo, isFalse);
      d = d.pickBefore(photos.first);
      expect(d.step, PairStep.after);
      expect(d.canGo, isFalse);
      d = d.pickAfter(photos.last);
      expect(d.canGo, isTrue);
      d = d.next();
      expect(d.step, PairStep.lineUp);
      expect(d.canGo, isFalse);
      expect(d.copyWith(name: ' Floor ').canGo, isTrue);
    });

    test('too-early after is ignored; a new later before drops the old after', () {
      var d = const PairDraft().pickBefore(photos.first);
      expect(d.pickAfter(kPhoto('x', DateTime(2026, 8, 31))).after, isNull);
      expect(d.pickAfter(kPhoto('x', DateTime(2026, 8, 31)), force: true).after, isNotNull);
      d = d.pickAfter(photos[1]);
      d = d.pickBefore(photos[3]); // Oct 1, later than the old after
      expect(d.after, isNull);
    });

    test('line up needs both photos', () {
      final d = const PairDraft().pickBefore(photos.first);
      expect(d.goTo(PairStep.lineUp).step, PairStep.after);
    });
  });
}
