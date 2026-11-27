import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_radius.dart';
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
    final options = TaskSnoozePicker.options(today);
    final tiles = [
      for (final option in options)
        _Tile(
          label: option.label,
          detail: format.format(option.date),
          onTap: () => onPick(option.date),
        ),
      _Tile(
        label: TaskSwipeCopy.pickDate,
        detail: TaskSwipeCopy.pickDateDetail,
        onTap: () => _pickDate(context),
      ),
    ];
    final gap = a.of(AuroraSpacing.space3);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(taskName, style: AuroraType.meta),
        SizedBox(height: a.of(AuroraSpacing.space4)),
        for (var row = 0; row < tiles.length; row += 2) ...[
          if (row > 0) SizedBox(height: gap),
          // Tiles in a row share the taller one's height at large text sizes.
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: tiles[row]),
                SizedBox(width: gap),
                Expanded(child: tiles[row + 1]),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// One bordered tile: the day label over its date.
class _Tile extends StatelessWidget {
  const _Tile({required this.label, required this.detail, required this.onTap});

  final String label;
  final String detail;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return AuroraPressable(
      onTap: onTap,
      semanticLabel: '$label, $detail',
      child: Container(
        constraints: BoxConstraints(
          minHeight: a.minControl(AuroraSizes.minTouch),
        ),
        padding: EdgeInsets.symmetric(
          horizontal: a.of(AuroraSpacing.space2),
          vertical: a.of(AuroraSpacing.space2),
        ),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: AuroraRadius.lg,
          border: Border.all(
            color: AuroraColors.inkBorderStrong,
            width: AuroraBorders.hairline,
          ),
        ),
        child: ExcludeSemantics(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: AuroraType.rowTitle,
                textAlign: TextAlign.center,
              ),
              Text(
                detail,
                style: AuroraType.rowDate,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
