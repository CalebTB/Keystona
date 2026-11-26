import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/widgets/aurora/aurora_row_transition.dart';
import '../../models/task_history.dart';
import '../shared/task_section_label.dart';
import 'task_history_entry.dart';
import 'task_history_skip_view.dart';

/// "Log": every completion and skip, newest first, on a timeline.
///
/// An entry that arrives while the screen is open (a past one logged, or Undo)
/// grows in at its place and flashes lime once (B4); the rest are at rest.
class TaskHistoryLogCard extends StatefulWidget {
  const TaskHistoryLogCard({super.key, required this.items});

  final List<TaskLogItem> items;

  @override
  State<TaskHistoryLogCard> createState() => _TaskHistoryLogCardState();
}

class _TaskHistoryLogCardState extends State<TaskHistoryLogCard> {
  late final Set<String> _known = {for (final i in widget.items) _idOf(i)};
  final Set<String> _fresh = <String>{};

  static String _idOf(TaskLogItem item) => switch (item) {
    CompletionLogItem(:final entry) => entry.completion.id,
    SkipLogItem(:final skip) => skip.id,
  };

  @override
  void didUpdateWidget(TaskHistoryLogCard old) {
    super.didUpdateWidget(old);
    for (final item in widget.items) {
      if (_known.add(_idOf(item))) _fresh.add(_idOf(item));
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.items;
    final a = context.aurora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const TaskSectionLabel(title: 'Log'),
        SizedBox(height: a.of(AuroraSpacing.space3)),
        Container(
          padding: a.symmetric(
            horizontal: AuroraSpacing.space6,
            vertical: AuroraSpacing.space7,
          ),
          decoration: BoxDecoration(
            borderRadius: AuroraRadius.xl,
            border: Border.all(
              color: AuroraColors.inkBorder,
              width: AuroraBorders.regular,
            ),
          ),
          child: Column(
            children: [
              for (var i = 0; i < items.length; i++)
                AuroraRowEnterOnce(
                  key: ValueKey(_idOf(items[i])),
                  active: _fresh.contains(_idOf(items[i])),
                  child: switch (items[i]) {
                    CompletionLogItem(:final entry) => TaskHistoryEntryView(
                      entry: entry,
                      isLast: i == items.length - 1,
                    ),
                    SkipLogItem(:final skip) => TaskHistorySkipView(
                      skip: skip,
                      isLast: i == items.length - 1,
                    ),
                  },
                ),
            ],
          ),
        ),
      ],
    );
  }
}
