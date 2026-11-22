import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_motion.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/snackbar_service.dart';
import '../../../maintenance/providers/offline_task_queue_provider.dart';
import '../../../maintenance/tasks_copy.dart';

/// D9: the slim banner of the offline queue. Ink "Offline · your changes will
/// sync" while changes wait, "Back online · syncing N changes" while they
/// send, lime "All synced" once the last one is acknowledged, then it leaves.
/// A rejected change shows a "Couldn't sync" toast (its row is already back).
class OfflineSyncBanner extends ConsumerWidget {
  const OfflineSyncBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(offlineTaskQueueProvider.select((s) => s.rejections), (
      prev,
      next,
    ) {
      if (next > (prev ?? 0)) {
        SnackbarService.showError(context, TasksCopy.syncRejected);
      }
    });
    final phase = ref.watch(offlineTaskQueueProvider.select((s) => s.phase));
    final syncing = ref.watch(
      offlineTaskQueueProvider.select((s) => s.syncing),
    );
    final animates = AuroraMotion.of(context).animates();
    final a = context.aurora;
    final text = switch (phase) {
      SyncBannerPhase.hidden => null,
      SyncBannerPhase.offline => TasksCopy.offlineBanner,
      SyncBannerPhase.syncing => TasksCopy.syncingBanner(syncing),
      SyncBannerPhase.allSynced => TasksCopy.allSynced,
    };
    final done = phase == SyncBannerPhase.allSynced;
    return AnimatedSize(
      duration: animates ? AuroraMotionOffline.bannerIn : Duration.zero,
      curve: AuroraMotion.out,
      alignment: Alignment.topCenter,
      child: text == null
          ? const SizedBox(width: double.infinity)
          : Padding(
              padding: EdgeInsets.only(bottom: a.of(AuroraSpacing.space5)),
              child: AnimatedContainer(
                duration: animates ? AuroraMotionOffline.bannerSwap : Duration.zero,
                height: a.of(AuroraMotionOffline.bannerHeight),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: done ? AuroraColors.lime : AuroraColors.ink,
                  borderRadius: BorderRadius.circular(
                    a.of(AuroraMotionOffline.bannerRadius),
                  ),
                ),
                child: AnimatedSwitcher(
                  duration: animates
                      ? AuroraMotionOffline.bannerSwap
                      : Duration.zero,
                  child: Semantics(
                    liveRegion: true,
                    key: ValueKey(text),
                    child: Text(
                      text,
                      style: AuroraType.buttonSm.copyWith(
                        fontSize: a.of(AuroraMotionOffline.bannerFont),
                        fontWeight: FontWeight.w700,
                        color: done
                            ? AuroraColors.limeDeep
                            : AuroraColors.paper,
                      ),
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}
