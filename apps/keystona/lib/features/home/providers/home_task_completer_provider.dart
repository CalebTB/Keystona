import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../maintenance/models/task_log_draft.dart';
import '../../maintenance/providers/task_detail_provider.dart';

part 'home_task_completer_provider.g.dart';

/// How Home checks a task off. Tests override it with a fake.
abstract interface class HomeTaskCompleter {
  /// Logs a completion on [on]; returns what is needed to undo it.
  Future<CompletionReceipt> complete(String taskId, DateTime on);

  Future<void> undo(String taskId, CompletionReceipt receipt);
}

/// Uses the Maintenance task-detail notifier, so the schedule rolls forward
/// the same way as on the Tasks tab.
class MaintenanceHomeTaskCompleter implements HomeTaskCompleter {
  MaintenanceHomeTaskCompleter(this._ref);

  final Ref _ref;

  @override
  Future<CompletionReceipt> complete(String taskId, DateTime on) => _withTask(
    taskId,
    (notifier) => notifier.logCompletion(
      TaskLogDraft(completedDate: on, doer: TaskDoer.me),
    ),
  );

  @override
  Future<void> undo(String taskId, CompletionReceipt receipt) =>
      _withTask(taskId, (notifier) => notifier.undoCompletion(receipt));

  /// The detail provider is auto-dispose: with no screen watching it (the
  /// offline queue replaying on launch), a bare `read` is disposed while the
  /// task is still being fetched and the write throws. Hold it open until the
  /// write is done.
  Future<T> _withTask<T>(
    String taskId,
    Future<T> Function(TaskDetailNotifier notifier) run,
  ) async {
    final hold = _ref.listen(taskDetailProvider(taskId), (_, _) {});
    try {
      return await run(_ref.read(taskDetailProvider(taskId).notifier));
    } finally {
      hold.close();
    }
  }
}

@riverpod
HomeTaskCompleter homeTaskCompleter(Ref ref) =>
    MaintenanceHomeTaskCompleter(ref);
