import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_home_tab_a.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../models/home_snapshot.dart';
import '../../services/setup_play_service.dart';
import 'get_set_up_panel.dart';
import 'setup_hero_section.dart';
import 'setup_navigation.dart';

/// The last setup step just finished: the hero stays and the setup area shows
/// "Your home is set up." (the keystone drops, the title rises) for a moment
/// before Home moves on to its normal layout.
class HomeSetupFinishBody extends StatelessWidget {
  const HomeSetupFinishBody({
    super.key,
    required this.snapshot,
    required this.play,
  });

  final HomeSnapshot snapshot;
  final SetupPlay? play;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SetupHeroSection(snapshot: snapshot),
        SizedBox(height: context.aurora.of(AuroraHomeTabSizes.sectionGap)),
        GetSetUpPanel(
          steps: snapshot.setupSteps,
          play: play,
          onStep: (_) {},
          onSeeHome: () => SetupNavigation.openHome(context),
        ),
      ],
    );
  }
}
