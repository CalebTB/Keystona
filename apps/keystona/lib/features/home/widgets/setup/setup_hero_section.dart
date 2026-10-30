import 'package:flutter/material.dart';

import '../../home_copy.dart';
import '../../models/home_snapshot.dart';
import '../../services/home_format.dart';
import '../../services/home_score_service.dart';
import '../shared/home_hero.dart';
import 'setup_navigation.dart';

/// The coral hero of the mid-setup and sparse states: the dash with its
/// "FIRST 30 DAYS" / "DAY n OF 30" caption, the pillars, and "Your home" with
/// "+ ADD MORE". Both rows open the home profile.
class SetupHeroSection extends StatelessWidget {
  const SetupHeroSection({super.key, required this.snapshot});

  final HomeSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final address = snapshot.address;
    return HomeHero(
      score: HomeScoreService.display(snapshot.score),
      rings: HomeScoreService.ringFractions(snapshot.score),
      eyebrow: address == null || address.isEmpty
          ? HomeCopy.heroEyebrow
          : '${HomeCopy.heroEyebrow} · ${address.toUpperCase()}',
      homeSuffix: HomeFormat.homeSuffix(snapshot.counts),
      showAddMore: true,
      onOpenHealth: () => SetupNavigation.openHomeProfile(context),
      onOpenHome: () => SetupNavigation.openHomeProfile(context),
    );
  }
}
