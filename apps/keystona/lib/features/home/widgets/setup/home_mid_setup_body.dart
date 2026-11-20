import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_home_tab_a.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../models/home_snapshot.dart';
import 'setup_checklist_card.dart';
import 'setup_guide_hider.dart';
import 'setup_hero_section.dart';
import 'setup_navigation.dart';
import 'setup_quick_actions.dart';

/// Mid setup (kit 2.24): the coral hero with its dash, the four-step
/// "Set up your home" card, and quick actions. No panel, no banners.
class HomeMidSetupBody extends StatelessWidget {
  const HomeMidSetupBody({super.key, required this.snapshot});

  final HomeSnapshot snapshot;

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
          builder: (context, hide) => SetupChecklistCard(
            steps: snapshot.setupSteps,
            onStep: (step) => SetupNavigation.openStep(
              context,
              step,
              hasHome: snapshot.propertyId != null,
            ),
            onHide: hide,
          ),
        ),
        gap,
        const SetupQuickActions(),
      ],
    );
  }
}
