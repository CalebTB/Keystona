import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/motion/arch/arch_geometry.dart';
import '../../../../core/motion/arch/arch_painter.dart';
import '../../../../core/motion/motion_loop.dart';
import '../../../../core/theme/aurora_arch.dart';
import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_motion.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../providers/home_offline_queue.dart';
import '../../providers/home_user_provider.dart';

/// Copy of the sync chip (board EvSync).
abstract final class HomeSyncCopy {
  static const String waiting = 'On your phone';
  static const String synced = 'All synced';
  static const String failed = 'Couldn’t sync';
}

/// What the chip shows.
enum HomeSyncPhase { none, waiting, synced, failed }

/// A9: the sync chip in the Home header (board EvSync). Bound to the real
/// offline queue only: it shows "On your phone" while a "Mark done" waits, a
/// coral keystone landing with "All synced" once the last entry is
/// acknowledged, or "Couldn't sync" when the server rejected one. With an
/// empty queue and nothing happening it is not there at all.
class HomeSyncChip extends ConsumerStatefulWidget {
  const HomeSyncChip({super.key});

  @override
  ConsumerState<HomeSyncChip> createState() => _HomeSyncChipState();
}

class _HomeSyncChipState extends ConsumerState<HomeSyncChip> {
  StreamSubscription<QueueEvent>? _events;
  HomeOfflineQueue? _queue;
  Timer? _hold;
  Timer? _gone;

  HomeSyncPhase _phase = HomeSyncPhase.none;
  bool _visible = true;
  bool _draining = false;
  int _acked = 0;
  bool _rejected = false;

  @override
  void initState() {
    super.initState();
    _events = HomeOfflineQueue.events.listen(_onEvent);
    ref.listenManual(homeLocalStoreProvider, (_, next) {
      _queue = next.value?.queue;
      if (!_draining && _phase == HomeSyncPhase.none) _showQueued();
    }, fireImmediately: true);
    ref.listenManual(homeUserIdProvider, (prev, _) {
      if (prev == null) return;
      _cancelTimers();
      _draining = false;
      _set(HomeSyncPhase.none);
    });
  }

  @override
  void dispose() {
    _events?.cancel();
    _cancelTimers();
    super.dispose();
  }

  void _cancelTimers() {
    _hold?.cancel();
    _gone?.cancel();
  }

  void _set(HomeSyncPhase next, {bool visible = true}) {
    if (_phase == next && _visible == visible) return;
    // initState runs before the first build: no rebuild to ask for yet.
    if (mounted && _built) {
      setState(() {
        _phase = next;
        _visible = visible;
      });
    } else {
      _phase = next;
      _visible = visible;
    }
  }

  bool _built = false;

  bool get _hasQueued => _queue?.all().isNotEmpty ?? false;

  void _showQueued() {
    if (_hasQueued) {
      _cancelTimers();
      _set(HomeSyncPhase.waiting);
    }
  }

  void _onEvent(QueueEvent e) {
    if (!mounted || e.userId != ref.read(homeUserIdProvider)) return;
    switch (e.kind) {
      case QueueEventKind.enqueued:
        _cancelTimers();
        _set(HomeSyncPhase.waiting);
      case QueueEventKind.removed:
        // During a drain every ack removes its entry; drainEnd decides.
        if (_draining) return;
        if (!_hasQueued && _phase == HomeSyncPhase.waiting) {
          _set(HomeSyncPhase.none);
        }
      case QueueEventKind.drainStart:
        _draining = true;
        _acked = 0;
        _rejected = false;
        _cancelTimers();
        _set(HomeSyncPhase.waiting);
      case QueueEventKind.acked:
        _acked++;
      case QueueEventKind.rejected:
        _rejected = true;
      case QueueEventKind.drainEnd:
        _draining = false;
        if (_hasQueued) {
          _set(HomeSyncPhase.waiting);
        } else if (_rejected) {
          _finish(HomeSyncPhase.failed);
        } else if (_acked > 0 || e.count > 0) {
          _finish(HomeSyncPhase.synced);
        } else {
          _set(HomeSyncPhase.none);
        }
    }
  }

  /// Shows [phase] for the hold, fades the chip, then removes it.
  void _finish(HomeSyncPhase phase) {
    _cancelTimers();
    _set(phase);
    final animates = AuroraMotion.of(context).animates();
    _hold = Timer(AuroraMotionSync.hold, () {
      if (!mounted) return;
      _set(phase, visible: false);
      _gone = Timer(animates ? AuroraMotionSync.fadeOut : Duration.zero, () {
        if (mounted) _set(HomeSyncPhase.none);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    _built = true;
    if (_phase == HomeSyncPhase.none) return const SizedBox.shrink();
    final animates = AuroraMotion.of(context).animates();
    return AnimatedOpacity(
      opacity: _visible ? 1 : 0,
      duration: animates ? AuroraMotionSync.fadeOut : Duration.zero,
      child: _SyncPill(phase: _phase),
    );
  }
}

class _SyncPill extends StatefulWidget {
  const _SyncPill({required this.phase});

  final HomeSyncPhase phase;

  @override
  State<_SyncPill> createState() => _SyncPillState();
}

class _SyncPillState extends State<_SyncPill>
    with TickerProviderStateMixin, MotionLoopMixin {
  late final AnimationController _bob;
  late final AnimationController _lock;

  @override
  AnimationController get loopController => _bob;

  @override
  void initState() {
    super.initState();
    _bob = AnimationController(
      vsync: this,
      duration: AuroraMotionSync.bobPeriod,
    );
    _lock = AnimationController(vsync: this, duration: AuroraMotionSync.lock);
    if (widget.phase == HomeSyncPhase.synced) _lock.value = 1;
  }

  @override
  void didUpdateWidget(_SyncPill old) {
    super.didUpdateWidget(old);
    if (old.phase != HomeSyncPhase.synced &&
        widget.phase == HomeSyncPhase.synced) {
      if (AuroraMotion.of(context).animates()) {
        _lock.forward(from: 0);
      } else {
        _lock.value = 1;
      }
    } else if (widget.phase == HomeSyncPhase.waiting) {
      _lock.value = 0;
    }
  }

  @override
  void dispose() {
    _bob.dispose();
    _lock.dispose();
    super.dispose();
  }

  static double _lerp(double a, double b, double t) => a + (b - a) * t;

  /// Keystone y (view-box units) while waiting: a linear up-and-down.
  static double bobOffset(double t) {
    final half = t < 0.5 ? t * 2 : (1 - t) * 2;
    return _lerp(AuroraMotionSync.bobHigh, AuroraMotionSync.bobLow, half);
  }

  static double lockOffset(double t) {
    const high = AuroraMotionSync.bobHigh;
    const fallEnd = AuroraMotionSync.lockFallEnd;
    const upEnd = AuroraMotionSync.lockUpEnd;
    const bounce = AuroraMotionSync.lockBounce;
    if (t < fallEnd) {
      return _lerp(high, 0, AuroraMotionSync.fallCurve.transform(t / fallEnd));
    }
    if (t < upEnd) {
      final u = (t - fallEnd) / (upEnd - fallEnd);
      return _lerp(0, bounce, AuroraMotionSync.upCurve.transform(u));
    }
    final u = (t - upEnd) / (1 - upEnd);
    return _lerp(bounce, 0, AuroraMotionSync.downCurve.transform(u));
  }

  ArchPose _pose() {
    final y = switch (widget.phase) {
      HomeSyncPhase.synced => lockOffset(_lock.value),
      HomeSyncPhase.waiting => bobOffset(_bob.value),
      _ => AuroraMotionSync.bobHigh,
    };
    return ArchPose(
      stones: [
        StonePose.rest,
        StonePose.rest,
        StonePose(offset: Offset(0, y)),
      ],
    );
  }

  ArchTone _tone() => ArchTone.paper.copyWith(
    key: widget.phase == HomeSyncPhase.synced
        ? AuroraColors.coral
        : AuroraMotionSync.keystoneWaiting,
  );

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final animates = AuroraMotion.of(context).animates();
    final phase = widget.phase;
    final label = switch (phase) {
      HomeSyncPhase.synced => HomeSyncCopy.synced,
      HomeSyncPhase.failed => HomeSyncCopy.failed,
      _ => HomeSyncCopy.waiting,
    };
    final color = switch (phase) {
      HomeSyncPhase.synced => AuroraColors.ink,
      HomeSyncPhase.failed => AuroraColors.amberDeep,
      _ => AuroraColors.inkSubtle,
    };
    final text = Text(
      label,
      key: ValueKey(label),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: AuroraType.chip.copyWith(
        fontSize: a.of(AuroraMotionSync.fontSize),
        fontWeight: FontWeight.w700,
        color: color,
      ),
    );
    return Semantics(
      liveRegion: true,
      label: label,
      excludeSemantics: true,
      child: Container(
        constraints: BoxConstraints(
          minWidth: a.of(AuroraMotionSync.minWidth),
          minHeight: a.of(AuroraMotionSync.height),
        ),
        padding: EdgeInsets.only(
          left: a.of(AuroraMotionSync.padLeft),
          right: a.of(AuroraMotionSync.padRight),
        ),
        decoration: BoxDecoration(
          borderRadius: AuroraRadius.full,
          border: Border.all(
            color: AuroraColors.inkTileBorder,
            width: AuroraBorders.regular,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // The three-piece arch is for sizes under 28 px; the board draws
            // the full arch at this size.
            AnimatedBuilder(
              animation: Listenable.merge(<Listenable>[_bob, _lock]),
              builder: (context, _) => ArchMark(
                size: a.of(AuroraMotionSync.archSize),
                geometry: ArchGeometry.full,
                tone: _tone(),
                pose: _pose(),
              ),
            ),
            SizedBox(width: a.of(AuroraMotionSync.gap)),
            Flexible(
              child: AnimatedSwitcher(
                duration: animates ? AuroraMotionSync.labelIn : Duration.zero,
                reverseDuration: animates
                    ? AuroraMotionSync.labelOut
                    : Duration.zero,
                layoutBuilder: (current, previous) => Stack(
                  alignment: Alignment.centerLeft,
                  children: [...previous, ?current],
                ),
                child: text,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
