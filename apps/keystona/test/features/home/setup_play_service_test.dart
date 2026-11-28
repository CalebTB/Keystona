import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/features/home/models/home_snapshot.dart';
import 'package:keystona/features/home/services/setup_play_service.dart';
import 'package:keystona/features/home/services/setup_steps_service.dart';

import '../../support/home_fixtures.dart';

HomeSnapshot _at({
  int systems = 2,
  bool reviewed = false,
  List<String> shutoffs = const [],
  int documents = 0,
  bool hidden = false,
}) {
  final counts = HomeCounts(
    systems: systems,
    shutoffsComplete: shutoffs,
    documents: documents,
    remindersSuggested: 24,
    systemNames: const ['Furnace'],
  );
  return HomeFixtures.sparse().copyWith(
    counts: counts,
    setupHidden: hidden,
    setupSteps: SetupStepsService.build(counts, remindersReviewed: reviewed),
  );
}

void main() {
  group('SetupPlayService.plan', () {
    test('a newly done step plays, from the old fraction', () {
      final play = SetupPlayService.plan(
        before: _at(),
        after: _at(reviewed: true),
        played: const {},
      )!;
      expect(play.fresh, {SetupStepId.reminders});
      expect(play.fromFraction, 0.25);
      expect(play.finish, isFalse);
    });

    test('nothing finished plays nothing', () {
      expect(
        SetupPlayService.plan(before: _at(), after: _at(), played: const {}),
        isNull,
      );
    });

    test('a step that already played this session does not play again', () {
      expect(
        SetupPlayService.plan(
          before: _at(),
          after: _at(reviewed: true),
          played: {SetupStepId.reminders},
        ),
        isNull,
      );
    });

    test('the last step finishes the setup', () {
      final before = _at(
        reviewed: true,
        shutoffs: const ['water', 'gas', 'electrical'],
      );
      final play = SetupPlayService.plan(
        before: before,
        after: _at(
          reviewed: true,
          shutoffs: const ['water', 'gas', 'electrical'],
          documents: 1,
        ),
        played: const {},
      )!;
      expect(play.finish, isTrue);
      expect(play.fresh, {SetupStepId.document});
    });

    test('a hidden guide plays nothing', () {
      expect(
        SetupPlayService.plan(
          before: _at(hidden: true),
          after: _at(hidden: true, reviewed: true),
          played: const {},
        ),
        isNull,
      );
    });
  });
}
