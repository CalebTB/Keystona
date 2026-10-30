import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/aurora_home_tab_a.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../home_nav.dart';
import '../../models/home_snapshot.dart';
import '../../providers/home_session_provider.dart';
import '../shared/home_banner_card.dart';

/// The urgent banners under the main block, stacked, each with an x that
/// hides it for the session. Every banner is followed by the section gap, so
/// nothing is left behind when all are hidden.
class HomeBannerStack extends ConsumerWidget {
  const HomeBannerStack({super.key, required this.banners});

  final List<HomeBanner> banners;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hidden = ref.watch(
      homeSessionProvider.select((s) => s.hiddenBannerIds),
    );
    final shown = [
      for (final b in banners)
        if (!hidden.contains(b.id)) b,
    ];
    if (shown.isEmpty) return const SizedBox.shrink();
    final a = context.aurora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final b in shown) ...[
          HomeBannerCard(
            key: ValueKey(b.id),
            banner: b,
            onTap: () => HomeNav.banner(context, b),
            onHide: () =>
                ref.read(homeSessionProvider.notifier).hideBanner(b.id),
          ),
          SizedBox(height: a.of(AuroraHomeTabSizes.sectionGap)),
        ],
      ],
    );
  }
}
