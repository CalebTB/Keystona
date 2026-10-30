import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/features/home/models/home_snapshot.dart';
import 'package:keystona/features/home/services/setup_steps_service.dart';

void main() {
  List<SetupStep> build(HomeCounts c, {bool reviewed = false}) =>
      SetupStepsService.build(c, remindersReviewed: reviewed);

  group('day one', () {
    final steps = build(const HomeCounts());

    test('shows three steps without reminders', () {
      expect(
        [for (final s in steps) s.id],
        [SetupStepId.systems, SetupStepId.shutoffs, SetupStepId.document],
      );
    });

    test('uses the kit copy', () {
      expect(steps[0].title, "Add your home's systems");
      expect(steps[0].meta, 'HVAC, WATER HEATER, ROOF · 3 MIN');
      expect(steps[1].title, 'Set up emergency shutoffs');
      expect(steps[1].meta, 'WATER, GAS, ELECTRIC · 2 MIN');
      expect(steps[2].title, 'Add one document');
      expect(steps[2].meta, 'A WARRANTY OR INSPECTION · 1 MIN');
    });

    test('about 6 minutes, 0 of 3, first CTA', () {
      expect(SetupStepsService.minutesLeft(steps), 6);
      expect(SetupStepsService.doneLabel(steps), '0 of 3 done');
      expect(SetupStepsService.ctaLabel(steps), 'Start with your systems');
    });
  });

  group('once a system exists', () {
    const counts = HomeCounts(
      systems: 2,
      shutoffsComplete: ['water'],
      remindersSuggested: 24,
      systemNames: ['Furnace', 'Water heater'],
    );
    final steps = build(counts);

    test('the reminders step joins, in kit order', () {
      expect(
        [for (final s in steps) s.id],
        [
          SetupStepId.systems,
          SetupStepId.reminders,
          SetupStepId.shutoffs,
          SetupStepId.document,
        ],
      );
    });

    test('mid-setup copy', () {
      expect(steps[0].title, 'Scan your systems');
      expect(steps[0].meta, 'FURNACE + WATER HEATER ADDED');
      expect(steps[0].done, isTrue);
      expect(steps[1].meta, 'WE SUGGESTED 24 · 2 MIN');
      expect(steps[2].title, 'Find your shutoffs');
      expect(steps[2].meta, 'WATER DONE · GAS AND ELECTRIC LEFT');
      expect(steps[2].progress, closeTo(1 / 3, 0.001));
      expect(steps[3].meta, 'YOUR INSPECTION REPORT IS A GOOD FIRST ONE');
      expect(SetupStepsService.doneLabel(steps), '1 of 4 done');
    });

    test('reviewing reminders completes that step', () {
      expect(build(counts, reviewed: true)[1].done, isTrue);
    });

    test('next step and CTA', () {
      expect(SetupStepsService.next(steps)!.id, SetupStepId.reminders);
      expect(SetupStepsService.ctaLabel(steps), 'Review your reminders');
    });
  });

  group('two steps left (sparse)', () {
    final steps = build(
      const HomeCounts(systems: 2, shutoffsComplete: ['water']),
      reviewed: true,
    );

    test('one-liner and next line', () {
      expect(SetupStepsService.leftLine(steps), '2 steps left · about 3 min');
      expect(
        SetupStepsService.next(steps)!.nextLine,
        'FIND YOUR GAS AND ELECTRIC SHUTOFFS',
      );
    });
  });

  test('shutoff copy for one or two done', () {
    expect(
      build(const HomeCounts(shutoffsComplete: ['water', 'gas']))[1].meta,
      'WATER AND GAS DONE · ELECTRIC LEFT',
    );
    expect(
      build(
        const HomeCounts(shutoffsComplete: ['water', 'gas', 'electrical']),
      )[1].meta,
      'WATER, GAS, ELECTRIC DONE',
    );
  });

  test('all done: complete, no next, "See my home"', () {
    final steps = build(
      const HomeCounts(
        systems: 1,
        documents: 1,
        shutoffsComplete: ['water', 'gas', 'electrical'],
      ),
      reviewed: true,
    );
    expect(SetupStepsService.isComplete(steps), isTrue);
    expect(SetupStepsService.next(steps), isNull);
    expect(SetupStepsService.ctaLabel(steps), 'See my home');
    expect(SetupStepsService.minutesLeft(steps), 0);
  });

  test('appliances alone count as systems added', () {
    expect(build(const HomeCounts(appliances: 1)).first.done, isTrue);
  });
}
