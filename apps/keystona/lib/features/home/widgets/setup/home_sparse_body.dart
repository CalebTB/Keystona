import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_home_tab_a.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../models/home_snapshot.dart';
import '../../services/setup_play_service.dart';
import '../shared/this_week_panel.dart';
import 'setup_guide_hider.dart';
import 'setup_hero_section.dart';
import 'setup_navigation.dart';
import 'setup_one_liner.dart';
import 'setup_quick_actions.dart';

/// Sparse (kit 2.25): the hero with "DAY n OF 30", the one-line "Finish
/// setting up" row, quick actions, and the panel with the "That's all for
/// now" note under Coming up.
class HomeSparseBody extends StatelessWidget {
  const HomeSparseBody({super.key, required this.snapshot, this.play});

  final HomeSnapshot snapshot;
  final SetupPlay? play;

  @override
  Widget build(BuildContext context) {
    final gap = SizedBox(
      height: context.aurora.of(AuroraHomeTabSizes.sectionGap),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SetupHeroSection(snapshot: snapshot),
        gap,
        SetupGuideHider(
          builder: (context, hide) => SetupOneLiner(
            steps: snapshot.setupSteps,
            onNext: (step) => SetupNavigation.openStep(
              context,
              step,
              hasHome: snapshot.propertyId != null,
            ),
            onHide: hide,
            play: play,
          ),
        ),
        gap,
        const SetupQuickActions(),
        gap,
        ThisWeekPanel(
          snapshot: snapshot,
          showScanNote: true,
          onTask: (task) => SetupNavigation.openTask(context, task.id),
          onSeeAllTasks: () => SetupNavigation.openAllTasks(context),
          onInsight: (insight) => SetupNavigation.openInsight(context, insight),
          onDone: (task) => SetupNavigation.openDoneTask(context, task),
        ),
      ],
    );
  }
}
