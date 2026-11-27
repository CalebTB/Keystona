import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/features/home/providers/home_task_completer_provider.dart';

import '../maintenance/detail/task_detail_test_support.dart';

void main() {
  test(
    'the real completer logs a completion with nobody watching the task',
    () async {
      final repo = FakeTaskDetailRepository(
        fixtureDetail(task: fixtureTask(due: daysFromToday(3))),
      );
      final gate = Completer<void>();
      repo.fetchGate = gate;
      Future<void>.delayed(const Duration(milliseconds: 50), gate.complete);
      final container = ProviderContainer(overrides: taskOverrides(repo));
      addTearDown(container.dispose);

      // Home watches the completer, so it is alive; the task detail is not.
      container.listen(homeTaskCompleterProvider, (_, _) {});
      final receipt = await container
          .read(homeTaskCompleterProvider)
          .complete('t1', today);

      expect(receipt.completionId, isNotEmpty);
      expect(repo.inserted, hasLength(1));
    },
  );
}
