import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/maintenance/providers/offline_task_queue_provider.dart';
import '../../services/providers/service_providers.dart';
import '../theme/aurora_colors.dart';
import '../theme/aurora_motion.dart';
import '../theme/aurora_scale.dart';
import '../theme/aurora_sizes.dart';
import '../theme/aurora_spacing.dart';
import '../theme/aurora_typography.dart';
import 'offline_copy.dart';

enum _BannerKind { offline, syncing, synced }

class _BannerContent {
  const _BannerContent(this.kind, this.title, this.detail);
  final _BannerKind kind;
  final String title;
  final String? detail;

  @override
  bool operator ==(Object other) =>
      other is _BannerContent &&
      other.kind == kind &&
      other.title == title &&
      other.detail == detail;

  @override
  int get hashCode => Object.hash(kind, title, detail);
}

/// The one offline indicator of the app (kit: HomeOffline): a full-width white
/// bar with an amber rule and amber-deep text, at the top of a screen's
/// content. [detail] is the second line, in caps, saying what still works
/// there. Place it in a [Column] above the content so it pushes it down.
///
/// With [syncsQueue] (Tasks) it also carries the sync after reconnecting, from
/// the real offline queue: "Back online · syncing N changes", then lime "All
/// synced", then it leaves. Everywhere else it shows offline, or nothing.
///
/// It reveals in [AuroraMotionOffline.bannerIn] and leaves in
/// [AuroraMotionOffline.bannerOut]; with Reduce Motion, or [hardCut]
/// (Emergency, R6), it appears and goes in one frame.
class OfflineBanner extends ConsumerStatefulWidget {
  const OfflineBanner({
    super.key,
    required this.detail,
    this.syncsQueue = false,
    this.hardCut = false,
  });

  /// The second line, already in caps ("UPLOADS WILL FINISH WHEN YOU'RE BACK").
  final String detail;

  /// Also shows the offline queue's sync phases.
  final bool syncsQueue;

  /// No motion in or out.
  final bool hardCut;

  static const ValueKey<String> boxKey = ValueKey('offline-banner');

  @override
  ConsumerState<OfflineBanner> createState() => _OfflineBannerState();
}

class _OfflineBannerState extends ConsumerState<OfflineBanner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  _BannerContent? _content;
  bool _online = true;
  SyncBannerPhase _phase = SyncBannerPhase.hidden;
  int _syncing = 0;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this);
    ref.listenManual(isOnlineProvider, (_, next) {
      _online = next.value ?? true;
      _update();
    }, fireImmediately: true);
    if (widget.syncsQueue) {
      ref.listenManual(
        offlineTaskQueueProvider.select((s) => (s.phase, s.syncing)),
        (_, next) {
          _phase = next.$1;
          _syncing = next.$2;
          _update();
        },
        fireImmediately: true,
      );
    }
    _ready = true;
  }

  @override
  void didUpdateWidget(OfflineBanner old) {
    super.didUpdateWidget(old);
    if (old.detail != widget.detail) _update();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  _BannerContent? _compute() {
    if (!_online) {
      return _BannerContent(
        _BannerKind.offline,
        OfflineCopy.title,
        widget.detail,
      );
    }
    if (!widget.syncsQueue) return null;
    return switch (_phase) {
      SyncBannerPhase.syncing => _BannerContent(
        _BannerKind.syncing,
        OfflineCopy.syncing(_syncing),
        null,
      ),
      SyncBannerPhase.allSynced => const _BannerContent(
        _BannerKind.synced,
        OfflineCopy.allSynced,
        null,
      ),
      _ => null,
    };
  }

  void _update() {
    final next = _compute();
    // The first reading, in initState: no context to read the motion from.
    final animate =
        _ready && !widget.hardCut && AuroraMotion.of(context).animates();
    if (next != null) {
      final changed = next != _content;
      _content = next;
      if (!_ready || !animate) {
        _c.value = 1;
      } else if (_c.value < 1) {
        _c.animateTo(
          1,
          duration: AuroraMotionOffline.bannerIn,
          curve: AuroraMotion.out,
        );
      }
      if (changed && _ready && mounted) setState(() {});
    } else if (_c.value > 0) {
      if (animate) {
        _c.animateTo(
          0,
          duration: AuroraMotionOffline.bannerOut,
          curve: AuroraMotion.inn,
        );
      } else {
        _c.value = 0;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final content = _content;
    final swap = AuroraMotion.of(context).animates() && !widget.hardCut
        ? AuroraMotionOffline.bannerSwap
        : Duration.zero;
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) {
        if (_c.value == 0 || content == null) return const SizedBox.shrink();
        return ClipRect(
          child: Align(
            alignment: Alignment.topCenter,
            heightFactor: _c.value,
            child: Opacity(opacity: _c.value, child: child),
          ),
        );
      },
      child: content == null
          ? null
          : AnimatedSwitcher(
              duration: swap,
              child: _Bar(
                key: ValueKey('${content.kind.name}/${content.title}'),
                content: content,
              ),
            ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({super.key, required this.content});

  final _BannerContent content;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final kind = content.kind;
    final (fill, rule, text, icon) = switch (kind) {
      _BannerKind.offline => (
        AuroraColors.paper,
        AuroraColors.amber,
        AuroraColors.amberDeep,
        Icons.wifi_off_rounded,
      ),
      _BannerKind.syncing => (
        AuroraColors.paper,
        AuroraColors.ink,
        AuroraColors.ink,
        Icons.sync_rounded,
      ),
      _BannerKind.synced => (
        AuroraColors.lime,
        AuroraColors.limeDeep,
        AuroraColors.limeDeep,
        Icons.check_circle_rounded,
      ),
    };
    final detail = content.detail;
    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        key: OfflineBanner.boxKey,
        width: double.infinity,
        padding: EdgeInsets.symmetric(
          horizontal: a.of(AuroraSpacing.screenPadH),
          vertical: a.of(AuroraSpacing.space4),
        ),
        decoration: BoxDecoration(
          color: fill,
          border: Border(
            bottom: BorderSide(
              color: rule,
              width: AuroraSharedSizes.offlineRule,
            ),
          ),
        ),
        child: Row(
          children: [
            ExcludeSemantics(
              child: Icon(icon, size: a.of(AuroraIconSizes.md), color: text),
            ),
            SizedBox(width: a.of(AuroraSpacing.space4)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    content.title,
                    style: AuroraSharedType.offlineTitle.copyWith(color: text),
                  ),
                  if (detail != null)
                    Text(
                      detail,
                      style: AuroraSharedType.offlineSub.copyWith(color: text),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
