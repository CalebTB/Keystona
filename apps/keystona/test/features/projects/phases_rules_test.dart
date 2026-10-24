import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/features/projects/phases_rules.dart';

import 'phases_test_support.dart';

void main() {
  group('money', () {
    test('groups thousands and keeps cents only when present', () {
      expect(PhasesRules.money(1200), r'$1,200');
      expect(PhasesRules.money(14500), r'$14,500');
      expect(PhasesRules.money(12.5), r'$12.50');
      expect(PhasesRules.money(0), r'$0');
    });

    test('parses typed amounts', () {
      expect(PhasesRules.parseAmount('6,000'), 6000);
      expect(PhasesRules.parseAmount(''), isNull);
    });
  });

  group('phaseMoney', () {
    final phases = kPhases();

    test('done on budget / under', () {
      expect(PhasesRules.phaseMoney(phases[0], 1200)!.line, r'$1,200 · on budget');
      expect(PhasesRules.phaseMoney(phases[1], 2640)!.line, r'$2,640 · $160 under');
      expect(PhasesRules.phaseMoney(phases[0], 1200)!.tone, PhaseTone.olive);
    });

    test('in progress shows spent of plan, amber from 80%, coral over', () {
      final tile = phases[2];
      expect(PhasesRules.phaseMoney(tile, 4580)!.line, r'$4,580 of $6,000');
      expect(PhasesRules.phaseMoney(tile, 4580)!.tone, PhaseTone.cobalt);
      expect(PhasesRules.phaseMoney(tile, 4800)!.tone, PhaseTone.amber);
      expect(PhasesRules.phaseMoney(tile, 6200)!.tone, PhaseTone.coral);
    });

    test('nothing spent says planned; nothing at all gives no line', () {
      expect(PhasesRules.phaseMoney(phases[3], 0)!.line, r'$600 planned');
      expect(PhasesRules.phaseMoney(kPhase('x', 'X', 9), 0), isNull);
    });
  });

  group('overview', () {
    test('title follows the active phase', () {
      expect(PhasesRules.summaryTitle(kPhases()), r'Phase 3 of 5 · Tile & fixtures');
    });

    test('title when nothing is active', () {
      final p = kPhases().map((x) => x.copyWith(status: 'planning')).toList();
      expect(PhasesRules.summaryTitle(p), '0 of 5 done');
      final done = kPhases().map((x) => x.copyWith(status: 'completed')).toList();
      expect(PhasesRules.summaryTitle(done), 'All 5 phases done');
    });

    test('skipped phases leave the count and the numbers', () {
      final p = kPhases();
      p[3] = p[3].copyWith(status: 'cancelled');
      expect(PhasesRules.summaryTitle(p), r'Phase 3 of 4 · Tile & fixtures');
      expect(PhasesRules.numbers(p)['paint'], isNull);
      expect(PhasesRules.numbers(p)['final'], '04');
    });

    test('date range and plan chip', () {
      expect(PhasesRules.summaryRange(kPhases()), 'AUG 31 → NOV 6');
      final planned = PhasesRules.plannedTotal(kPhases());
      expect(planned, 13000);
      expect(PhasesRules.planChip(planned, 14500).text, r'$1,500 UNASSIGNED');
      expect(PhasesRules.planChip(planned, 12000).text, r'$1,000 OVER');
      expect(PhasesRules.planChip(planned, 13000).text, 'ALL ASSIGNED');
    });

    test('dates line', () {
      expect(PhasesRules.datesLine(kPhases()[0]), 'AUG 31 – SEP 5 · 6 DAYS');
      expect(PhasesRules.datesLine(kPhases()[4]), 'NOV 6');
      expect(PhasesRules.datesLine(kPhase('x', 'X', 1)), 'NOT SCHEDULED YET');
    });
  });

  group('notes and rules', () {
    test('clash note when order and dates disagree', () {
      final p = kPhases();
      // Order is by sort_order, so swap the sort orders, not the list items.
      final swapped = [
        p[0],
        p[1],
        p[3].copyWith(sortOrder: p[2].sortOrder),
        p[2].copyWith(sortOrder: p[3].sortOrder),
        p[4],
      ];
      expect(PhasesRules.clashNote(swapped), contains('now comes before'));
      expect(PhasesRules.clashNote(p), isNull);
    });

    test('schedule help: days, runs into next, ends before start', () {
      final p = kPhases();
      final tile = p[2];
      final ok = PhasesRules.scheduleHelp(
        phases: p,
        phaseId: tile.id,
        start: tile.plannedStartDate,
        end: tile.plannedEndDate,
      )!;
      expect(ok.text, '26 DAYS · PAINT & TRIM STARTS OCT 26');
      expect(ok.tone, PhaseTone.quiet);
      final clash = PhasesRules.scheduleHelp(
        phases: p,
        phaseId: tile.id,
        start: tile.plannedStartDate,
        end: DateTime(2026, 10, 30),
      )!;
      expect(clash.text, contains('RUNS INTO PAINT & TRIM'));
      expect(clash.tone, PhaseTone.amber);
      final bad = PhasesRules.scheduleHelp(
        phases: p,
        phaseId: tile.id,
        start: DateTime(2026, 10, 23),
        end: DateTime(2026, 9, 1),
      )!;
      expect(bad.invalid, isTrue);
    });

    test('all done and the other active phase', () {
      final p = kPhases();
      expect(PhasesRules.allCountedDone(p), isFalse);
      expect(PhasesRules.otherActive(p, 'paint')?.id, 'tile');
      final done = [for (final x in p) x.copyWith(status: 'completed')];
      expect(PhasesRules.allCountedDone(done), isTrue);
      final skippedRest = [
        for (final x in p)
          x.copyWith(status: x.id == 'demo' ? 'completed' : 'cancelled'),
      ];
      expect(PhasesRules.allCountedDone(skippedRest), isTrue);
    });
  });
}
