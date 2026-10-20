import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/features/home_profile/home_year_built_copy.dart';
import 'package:keystona/features/home_profile/lifespan/lifespan_reading.dart';
import 'package:keystona/features/home_profile/models/system_reading.dart';
import 'package:keystona/features/home_profile/models/systems_list_view.dart';
import 'package:keystona/features/home_profile/repositories/home_item_mapper.dart';
import 'package:keystona/features/home_profile/widgets/shared/item_list_row.dart';
import 'package:keystona/features/home_profile/widgets/shared/item_row_group.dart';
import 'package:keystona/features/home_profile/widgets/system_detail/system_lifespan_card.dart';

import 'support/fake_systems.dart';
import 'support/home_widget_harness.dart';

final now = DateTime(2026, 10, 4);

LifespanReading estimated({int life = 40}) =>
    LifespanReading.from(yearBuilt: 1998, lifeYears: life, now: now);

Widget estimatedRow({bool compact = false}) => ItemRowGroup(
  children: [
    ItemListRow(
      icon: Icons.bolt_outlined,
      name: 'Electrical panel with a long name that has to wrap somewhere',
      subtitle: 'Hartwell 200A · Garage',
      reading: estimated(),
      taskCount: 3,
      compact: compact,
    ),
  ],
);

void main() {
  group('start-date order for a system', () {
    test('1. a user-entered install date wins over the year built', () {
      final r = LifespanReading.from(
        start: DateTime(2015, 6, 1),
        yearBuilt: 1998,
        lifeYears: 20,
        now: now,
      );
      expect(r.startYear, 2015);
      expect(r.isEstimated, isFalse);
    });

    test('2. a scan manufacture date is the install date, so it wins too', () {
      final system = aSystem('a', installed: '2019-02-01');
      final r = system.reading(now: now, yearBuilt: 1998);
      expect(r.startYear, 2019);
      expect(r.isEstimated, isFalse);
    });

    test('3. no install date falls back to the year built, as an estimate', () {
      final r = estimated(life: 30);
      expect(r.isEstimated, isTrue);
      expect(r.startYear, 1998);
      expect(r.ageYears, closeTo(28.75, 0.01));
      expect(r.replaceYear, 2028);
      expect(r.band, LifespanBand.endOfLife);
      expect(r.statusLabel, 'AT END OF LIFE');
    });

    test('3b. the estimate feeds the same 75 / 90 / 100 bands', () {
      LifespanBand? band(int life) =>
          LifespanReading.from(yearBuilt: 1996, lifeYears: life, now: now).band;
      expect(band(60), LifespanBand.plenty);
      expect(band(35), LifespanBand.aging);
      expect(band(32), LifespanBand.endOfLife);
      expect(band(25), LifespanBand.past);
    });

    test('4. no install date and no year built is unknown, as today', () {
      final r = LifespanReading.from(lifeYears: 20, now: now);
      expect(r.isEstimated, isFalse);
      expect(r.ageYears, isNull);
      expect(r.startYear, isNull);
      expect(r.band, isNull);
    });

    test('a year built in the future or zero is ignored', () {
      for (final y in [0, 2027]) {
        final r = LifespanReading.from(yearBuilt: y, lifeYears: 20, now: now);
        expect(r.isEstimated, isFalse);
        expect(r.ageYears, isNull);
      }
    });

    test('a system with no date reads the property year via reading()', () {
      final system = aSystem('b', installed: null, life: 20);
      expect(system.reading(now: now).ageYears, isNull);
      expect(system.reading(now: now, yearBuilt: 1998).isEstimated, isTrue);
    });
  });

  group('lists and totals use the estimate', () {
    test('items and the aging count read the year built', () {
      final old = aSystem('old', installed: null, life: 20);
      expect(SystemsListView.agingCount([old], now: now), 0);
      expect(SystemsListView.agingCount([old], yearBuilt: 1998, now: now), 1);
      final item = SystemsListView.items(
        [old],
        yearBuilt: 1998,
        now: now,
      ).single;
      expect(item.reading.isEstimated, isTrue);
    });
  });

  group('HomeItemMapper', () {
    final row = {
      'id': 'x',
      'category': 'other',
      'name': 'X',
      'expected_lifespan_min': 10,
      'expected_lifespan_max': 20,
    };

    test('a system with no install date reads the year built', () {
      final i = HomeItemMapper.system(row, now, yearBuilt: 1998);
      expect(i.reading.isEstimated, isTrue);
      expect(i.reading.replaceYear, 2013);
    });

    test('an appliance never falls back to the year built', () {
      final i = HomeItemMapper.appliance(row, now);
      expect(i.reading.isEstimated, isFalse);
      expect(i.reading.ageYears, isNull);
    });

    test('without a year built a system stays unknown', () {
      final i = HomeItemMapper.system(row, now);
      expect(i.reading.ageYears, isNull);
    });
  });

  group('the estimated marker', () {
    testWidgetResponsive('regular row', () => estimatedRow());
    testWidgetResponsive('compact row', () => estimatedRow(compact: true));
    testWidgetResponsive(
      'lifespan card',
      () => SystemLifespanCard(
        system: aSystem('c', installed: null, life: 40),
        yearBuilt: 1998,
        now: now,
      ),
    );

    testWidgets('regular row: footnote at the left, task count at the right', (
      t,
    ) async {
      await pumpPhone(t, estimatedRow());
      final row = t.getRect(find.byType(ItemListRow));
      final note = find.text('REPLACE ~2038 · ESTIMATED');
      expect(note, findsOneWidget);
      expect(
        t.getTopLeft(note).dx,
        t.getTopLeft(find.textContaining('Electrical panel')).dx,
      );
      expect(
        t.getTopRight(find.text('3 TASKS')).dx,
        closeTo(row.right - 14, 1),
      );
    });

    testWidgets('a row with no other note says it is estimated', (t) async {
      await pumpPhone(
        t,
        ItemRowGroup(
          children: [
            ItemListRow(
              icon: Icons.bolt_outlined,
              name: 'Panel',
              reading: LifespanReading.from(yearBuilt: 2020, now: now),
            ),
          ],
        ),
      );
      expect(find.text(HomeYearBuiltCopy.rowNote), findsOneWidget);
    });

    testWidgets(
      'compact row says estimated under the name, chevron at the edge',
      (t) async {
        await pumpPhone(t, estimatedRow(compact: true));
        final row = t.getRect(find.byType(ItemListRow));
        final age = find.text(HomeYearBuiltCopy.rowNote);
        expect(age, findsOneWidget);
        expect(
          t.getTopLeft(age).dx,
          t.getTopLeft(find.textContaining('Electrical panel')).dx,
        );
        expect(
          t.getTopLeft(age).dy,
          greaterThan(t.getTopLeft(find.textContaining('Electrical panel')).dy),
        );
        expect(
          t.getTopRight(find.byIcon(Icons.chevron_right)).dx,
          lessThanOrEqualTo(row.right),
        );
      },
    );

    testWidgets('card: estimate line at the left, replace year at the right', (
      t,
    ) async {
      await pumpPhone(
        t,
        SystemLifespanCard(
          system: aSystem('c', installed: null, life: 40),
          yearBuilt: 1998,
          now: now,
        ),
      );
      final card = t.getRect(find.byType(SystemLifespanCard));
      final start = find.text('ESTIMATED FROM YEAR BUILT 1998');
      expect(start, findsOneWidget);
      expect(t.getTopLeft(start).dx, closeTo(card.left + 14 + 1, 3));
      expect(
        t.getTopRight(find.text('REPLACE AROUND 2038')).dx,
        closeTo(card.right - 14 - 1, 3),
      );
      expect(
        find.textContaining(
          HomeYearBuiltCopy.bodyLead.trim(),
          findRichText: true,
        ),
        findsOneWidget,
      );
    });

    testWidgets('a dated system shows no estimate wording', (t) async {
      await pumpPhone(
        t,
        SystemLifespanCard(
          system: aSystem('d', installed: '2021-03-01'),
          yearBuilt: 1998,
          now: now,
        ),
      );
      expect(find.textContaining('ESTIMATED'), findsNothing);
      expect(find.text('INSTALLED MAR 2021'), findsOneWidget);
    });
  });
}
