import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../../../core/widgets/aurora/aurora_sheet.dart';
import '../../models/task_schedule.dart';
import 'task_swipe_copy.dart';

/// "Snooze until…": Tomorrow, This weekend, Next week, or a picked date.
/// Resolves to the day the task comes back, or null when dismissed.
abstract final class TaskSnoozePicker {
  /// Tomorrow, the coming Saturday and the coming Monday after [today].
  static List<({String label, DateTime date})> options(DateTime today) {
    final day = TaskSchedule.dayOf(today);
    final toSaturday = (DateTime.saturday - day.weekday) % 7;
    final toMonday = (DateTime.monday - day.weekday) % 7;
    return [
      (
        label: TaskSwipeCopy.tomorrow,
        date: DateTime(day.year, day.month, day.day + 1),
      ),
      (
        label: TaskSwipeCopy.thisWeekend,
        date: DateTime(
          day.year,
          day.month,
          day.day + (toSaturday == 0 ? 7 : toSaturday),
        ),
      ),
      (
        label: TaskSwipeCopy.nextWeek,
        date: DateTime(
          day.year,
          day.month,
          day.day + (toMonday == 0 ? 7 : toMonday),
        ),
      ),
    ];
  }

  static Future<DateTime?> show(
    BuildContext context, {
    required String taskName,
    required DateTime today,
  }) {
    return AuroraSheet.show<DateTime>(
      context,
      title: TaskSwipeCopy.snoozeUntil,
      height: AuroraSheetHeight.medium,
      child: Builder(
        builder: (sheet) => _PickerBody(
          taskName: taskName,
          today: today,
          onPick: (date) => Navigator.of(sheet).pop(date),
        ),
      ),
    );
  }
}

class _PickerBody extends StatelessWidget {
  const _PickerBody({
    required this.taskName,
    required this.today,
    required this.onPick,
  });

  final String taskName;
  final DateTime today;
  final ValueChanged<DateTime> onPick;

  Future<void> _pickDate(BuildContext context) async {
    final day = TaskSchedule.dayOf(today);
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(day.year, day.month, day.day + 1),
      firstDate: DateTime(day.year, day.month, day.day + 1),
      lastDate: DateTime(day.year + 2, day.month, day.day),
    );
    if (picked != null) onPick(TaskSchedule.dayOf(picked));
  }

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final format = DateFormat('EEE, MMM d');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(taskName, style: AuroraType.meta),
        SizedBox(height: a.of(AuroraSpacing.space4)),
        for (final option in TaskSnoozePicker.options(today))
          _Option(
            label: option.label,
            detail: format.format(option.date),
            onTap: () => onPick(option.date),
          ),
        _Option(label: TaskSwipeCopy.pickDate, onTap: () => _pickDate(context)),
      ],
    );
  }
}

class _Option extends StatelessWidget {
  const _Option({required this.label, required this.onTap, this.detail});

  final String label;
  final String? detail;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return AuroraPressable(
      onTap: onTap,
      semanticLabel: detail == null ? label : '$label, $detail',
      child: Container(
        constraints: BoxConstraints(
          minHeight: a.minControl(AuroraSizes.minTouch),
        ),
        alignment: Alignment.centerLeft,
        decoration: const BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: AuroraColors.inkBorder,
              width: AuroraBorders.hairline,
            ),
          ),
        ),
        child: ExcludeSemantics(
          child: Row(
            children: [
              Expanded(child: Text(label, style: AuroraType.rowTitle)),
              if (detail != null) Text(detail!, style: AuroraType.rowDate),
            ],
          ),
        ),
      ),
    );
  }
}
