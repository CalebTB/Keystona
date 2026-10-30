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
  Future<CompletionReceipt> complete(String taskId, DateTime on) => _ref
      .read(taskDetailProvider(taskId).notifier)
      .logCompletion(TaskLogDraft(completedDate: on, doer: TaskDoer.me));

  @override
  Future<void> undo(String taskId, CompletionReceipt receipt) =>
      _ref.read(taskDetailProvider(taskId).notifier).undoCompletion(receipt);
}

@riverpod
HomeTaskCompleter homeTaskCompleter(Ref ref) =>
    MaintenanceHomeTaskCompleter(ref);
