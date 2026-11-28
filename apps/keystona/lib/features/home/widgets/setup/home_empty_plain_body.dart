import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_home_tab_a.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../models/home_snapshot.dart';
import '../../services/setup_play_service.dart';
import 'empty_score_card.dart';
import 'get_set_up_panel.dart';
import 'setup_navigation.dart';

/// Day one (kit 2.1): no coral hero and no quick actions, a dashed empty score
/// card and the three-step "Get set up" panel.
class HomeEmptyPlainBody extends StatelessWidget {
  const HomeEmptyPlainBody({super.key, required this.snapshot, this.play});

  final HomeSnapshot snapshot;
  final SetupPlay? play;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const EmptyScoreCard(),
        SizedBox(height: a.of(AuroraHomeTabSizes.sectionGap)),
        GetSetUpPanel(
          steps: snapshot.setupSteps,
          play: play,
          onStep: (step) => SetupNavigation.openStep(
            context,
            step,
            hasHome: snapshot.propertyId != null,
          ),
          onSeeHome: () => SetupNavigation.openHome(context),
        ),
      ],
    );
  }
}
