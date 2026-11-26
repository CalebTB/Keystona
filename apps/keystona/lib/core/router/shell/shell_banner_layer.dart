import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../features/home/widgets/offline/offline_sync_banner.dart';
import '../../../services/providers/service_providers.dart';
import '../../theme/aurora_motion.dart';
import '../../theme/aurora_scale.dart';
import '../../theme/aurora_sizes.dart';
import 'shell_banner_pill.dart';
import 'shell_copy.dart';

/// The floating banners above the tab bar: 12 pt from each side and 96 pt from
/// the bottom of the screen at the 390 pt reference (12 pt above the tab bar),
/// all scaled with `context.aurora`. Place it in a [Stack] that fills the area
/// above the tab bar ([ShellBannerLayer.bottomInset] is measured from there).
///
/// Which tab shows which banner, so a screen never shows two offline
/// messages:
///  * Tasks (index [tasksTab]): D9, the offline queue's banner (offline,
///    syncing, All synced). It speaks only while changes wait or sync.
///  * Docs (index [docsTab]): D5, "Offline · uploads will finish when you’re
///    back", whenever the device is offline.
///  * Home and Projects: nothing. They draw the kit's inline banners
///    (`HomeOfflineBanner`, `OfflineBanner` in phases and budget). Settings
///    has nothing to wait for.
///
/// Emergency (R6): no motion over `/emergency/**`. The banner is hidden in one
/// frame (hard cut) while [emergency] is true, and it does not appear while
/// Emergency is open. Once Emergency ends it comes back with its normal
/// slide-in.
///
/// It never takes taps: only the pill itself occupies space, and it ignores
/// pointers.
class ShellBannerLayer extends ConsumerWidget {
  const ShellBannerLayer({
    super.key,
    required this.tabIndex,
    required this.emergency,
  });

  static const int docsTab = 1;
  static const int tasksTab = 2;

  final int tabIndex;
  final bool emergency;

  /// Offset of the banner's bottom edge from the bottom of the area above the
  /// tab bar, for a tab bar of its minimum height.
  static double bottomInset(AuroraScale a) =>
      a.of(AuroraMotionShell.bannerBottom) - a.of(AuroraSizes.tabBarHeight);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = context.aurora;
    final online = ref.watch(isOnlineProvider).value ?? true;
    return Positioned(
      left: a.of(AuroraMotionShell.bannerSide),
      right: a.of(AuroraMotionShell.bannerSide),
      bottom: bottomInset(a),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          OfflineSyncBanner(
            active: tabIndex == tasksTab && !emergency,
            hardCut: emergency,
          ),
          ShellBannerPill(
            text: tabIndex == docsTab && !online && !emergency
                ? ShellCopy.offlineUploads
                : null,
            hardCut: emergency,
          ),
        ],
      ),
    );
  }
}
