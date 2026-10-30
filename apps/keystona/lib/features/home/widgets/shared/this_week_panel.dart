import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_home_tab_a.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../home_copy.dart';
import '../../models/home_snapshot.dart';
import '../../models/home_task.dart';
import 'coming_up_list.dart';
import 'done_list.dart';
import 'home_segmented_control.dart';
import 'insights_list.dart';

/// The one panel under the quick actions: Coming up, Insights and Done in a
/// segmented control (kit: "option H, one panel").
class ThisWeekPanel extends StatefulWidget {
  const ThisWeekPanel({
    super.key,
    required this.snapshot,
    required this.onTask,
    required this.onSeeAllTasks,
    required this.onInsight,
    required this.onDone,
    this.showScanNote = false,
  });

  final HomeSnapshot snapshot;
  final ValueChanged<HomeTask> onTask;
  final VoidCallback onSeeAllTasks;
  final ValueChanged<HomeInsight> onInsight;
  final ValueChanged<HomeDoneTask> onDone;

  /// Sparse state: the "That's all for now" note instead of "See all".
  final bool showScanNote;

  @override
  State<ThisWeekPanel> createState() => _ThisWeekPanelState();
}

class _ThisWeekPanelState extends State<ThisWeekPanel> {
  /// Selected segment: 0 Coming up, 1 Insights, 2 Done.
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final s = widget.snapshot;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HomeSegmentedControl(
          labels: [
            HomeCopy.tab(HomeCopy.tabComingUp, s.upcomingCount),
            HomeCopy.tab(HomeCopy.tabInsights, s.insights.length),
            HomeCopy.tab(HomeCopy.tabDone, s.doneCount),
          ],
          selected: _tab,
          onChanged: (i) => setState(() => _tab = i),
        ),
        SizedBox(height: a.of(AuroraHomeTabSizes.panelGap)),
        switch (_tab) {
          0 => ComingUpList(
            tasks: s.upcoming,
            total: s.upcomingCount,
            today: s.now,
            onTask: widget.onTask,
            onSeeAll: widget.onSeeAllTasks,
            showNote: widget.showScanNote,
          ),
          1 => InsightsList(insights: s.insights, onInsight: widget.onInsight),
          _ => DoneList(items: s.done, onItem: widget.onDone),
        },
      ],
    );
  }
}
