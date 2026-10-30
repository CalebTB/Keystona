import 'package:freezed_annotation/freezed_annotation.dart';

part 'home_task.freezed.dart';
part 'home_task.g.dart';

/// One open task as the Home tab shows it (overdue card, Coming up rows).
///
/// Dates are calendar dates (local midnight). Costs and minutes are optional:
/// a missing value is simply left out of the mono meta line.
@freezed
abstract class HomeTask with _$HomeTask {
  const factory HomeTask({
    required String id,
    required String name,
    required DateTime dueDate,

    /// `maintenance_tasks.description`; the consequence line on the overdue
    /// card ("Skipping it risks about $200 in repairs.").
    String? description,
    int? estimatedMinutes,
    double? estimatedCost,

    /// `diy`, `either` or `professional` (`maintenance_tasks.diy_or_pro`).
    String? diyOrPro,
    @Default(<String>[]) List<String> toolsNeeded,

    /// Task category, the fallback mono label when no system is linked.
    String? category,

    /// Name of the linked system or appliance ("Furnace").
    String? itemName,
  }) = _HomeTask;

  factory HomeTask.fromJson(Map<String, dynamic> json) =>
      _$HomeTaskFromJson(json);
}

/// One finished task in the Done tab.
@freezed
abstract class HomeDoneTask with _$HomeDoneTask {
  const factory HomeDoneTask({
    required String taskId,
    required String name,
    required DateTime completedDate,
  }) = _HomeDoneTask;

  factory HomeDoneTask.fromJson(Map<String, dynamic> json) =>
      _$HomeDoneTaskFromJson(json);
}
