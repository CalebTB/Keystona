import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/router/shell/shell_banner_pill.dart';
import '../../../maintenance/providers/offline_task_queue_provider.dart';
import '../../../maintenance/tasks_copy.dart';

/// D9: the banner of the offline queue. Ink "Offline · your changes will
/// sync" while changes wait, "Back online · syncing N changes" while they
/// send, lime "All synced" once the last one is acknowledged (S1: only after
/// real acks, the phase comes from the queue's own events), then it leaves.
///
/// It is hosted once by the app shell, floating above the tab bar (see
/// `ShellBannerLayer`), and is shown only while [active] (the Tasks tab). A
/// rejected change shows its "Couldn't sync" toast from the Tasks tab itself.
class OfflineSyncBanner extends ConsumerWidget {
  const OfflineSyncBanner({
    super.key,
    this.active = true,
    this.hardCut = false,
  });

  /// False hides it (another tab, or Emergency) without losing the phase.
  final bool active;

  /// Emergency (R6): no motion in or out.
  final bool hardCut;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final phase = ref.watch(offlineTaskQueueProvider.select((s) => s.phase));
    final syncing = ref.watch(
      offlineTaskQueueProvider.select((s) => s.syncing),
    );
    final text = switch (phase) {
      SyncBannerPhase.hidden => null,
      SyncBannerPhase.offline => TasksCopy.offlineBanner,
      SyncBannerPhase.syncing => TasksCopy.syncingBanner(syncing),
      SyncBannerPhase.allSynced => TasksCopy.allSynced,
    };
    return ShellBannerPill(
      text: active ? text : null,
      done: phase == SyncBannerPhase.allSynced,
      hardCut: hardCut,
    );
  }
}
