import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/aurora_audit_setup.dart';
import '../../../core/theme/aurora_motion.dart';
import '../models/home_snapshot.dart';
import '../providers/home_session_provider.dart';
import '../services/home_state_service.dart';
import '../services/setup_play_service.dart';
import 'away/home_returning_body.dart';
import 'healthy/home_healthy_body.dart';
import 'overdue/home_at_risk_body.dart';
import 'overdue/home_needs_attention_body.dart';
import 'setup/home_empty_plain_body.dart';
import 'setup/home_mid_setup_body.dart';
import 'setup/home_setup_finish_body.dart';
import 'setup/home_sparse_body.dart';
import 'shared/home_tab_activity.dart';

/// Picks the body for the snapshot's state. Offline is not a state: each body
/// reads `snapshot.online`.
///
/// Changes that involve the setup guide (a layout swap, or the guide ending)
/// crossfade while the height glides; everything else changes in place. When
/// a step finishes while Home is the tab on screen, the layout that shows
/// after the change plays the A8 motion; the last step shows the finished
/// panel for a moment first. Anywhere else (first load, another tab, Reduce
/// Motion) the end state shows at once.
class HomeBody extends ConsumerStatefulWidget {
  const HomeBody({super.key, required this.snapshot});

  final HomeSnapshot snapshot;

  @override
  ConsumerState<HomeBody> createState() => _HomeBodyState();
}

class _HomeBodyState extends ConsumerState<HomeBody>
    with SingleTickerProviderStateMixin {
  late final AnimationController _finish;
  SetupPlay? _play;
  bool _animated = false;
  bool _finishing = false;

  /// The layout on screen. A switch while no motion plays remounts the
  /// switcher ([_epoch]) so it cuts at once: an entry fades with the duration
  /// it was created with, so one duration for both cases would not work.
  late Object _layout = _layoutKey(HomeStateService.select(widget.snapshot));
  int _epoch = 0;

  @override
  void initState() {
    super.initState();
    _finish = AnimationController(
      vsync: this,
      duration:
          AuroraMotionSetup.panelDelay +
          AuroraMotionSetup.panelRise +
          AuroraAuditSetup.finishHold,
    )..addStatusListener(_onFinish);
  }

  void _onFinish(AnimationStatus status) {
    if (status == AnimationStatus.completed && mounted) {
      setState(() {
        _finishing = false;
        _settleLayout();
      });
    }
  }

  @override
  void didUpdateWidget(HomeBody old) {
    super.didUpdateWidget(old);
    final after = widget.snapshot;
    final canPlay =
        AuroraMotion.of(context).animates() && HomeTabActivity.of(context);
    final play = canPlay
        ? SetupPlayService.plan(
            before: old.snapshot,
            after: after,
            played: ref.read(homeSessionProvider).playedSetupSteps,
          )
        : null;
    _play = play;
    if (play != null) {
      // Once per observed change (not per rebuild), and idempotent.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final s = ref.read(homeSessionProvider.notifier); // state-leak-ok
        s.markSetupStepsPlayed(play.fresh);
      });
      if (play.finish) {
        _finishing = true;
        _finish.forward(from: 0);
      }
    } else if (_finishing && HomeStateService.setupActive(after)) {
      _finishing = false;
      _finish.stop();
    }
    _animated = play != null || _finishing;
    _settleLayout();
  }

  void _settleLayout() {
    final next = _layoutKey(HomeStateService.select(widget.snapshot));
    if (next == _layout) return;
    if (!_animated) _epoch++;
    _layout = next;
  }

  @override
  void dispose() {
    _finish.dispose();
    super.dispose();
  }

  /// Layouts that swap with a crossfade carry their own key; every other
  /// state shares one, so changes between them stay in place.
  Object _layoutKey(HomeState state) => _finishing
      ? 'setup-finish'
      : switch (state) {
          HomeState.emptyPlain ||
          HomeState.midSetup ||
          HomeState.sparse => state,
          _ => 'main',
        };

  Widget _body(HomeState state) {
    final snapshot = widget.snapshot;
    if (_finishing) {
      return HomeSetupFinishBody(snapshot: snapshot, play: _play);
    }
    return switch (state) {
      HomeState.emptyPlain => HomeEmptyPlainBody(
        snapshot: snapshot,
        play: _play,
      ),
      HomeState.midSetup => HomeMidSetupBody(snapshot: snapshot, play: _play),
      HomeState.sparse => HomeSparseBody(snapshot: snapshot, play: _play),
      HomeState.healthy => HomeHealthyBody(snapshot: snapshot),
      HomeState.needsAttention => HomeNeedsAttentionBody(snapshot: snapshot),
      HomeState.atRisk => HomeAtRiskBody(snapshot: snapshot),
      HomeState.returning => HomeReturningBody(snapshot: snapshot),
    };
  }

  /// Only the shown layout sizes the box; the one leaving fades out on top,
  /// clipped by the size animation, so the height glides during the fade.
  ///
  /// Every child is a keyed [Positioned] (the shown one has no offsets, so the
  /// stack still sizes to it). A layout that moves from shown to leaving then
  /// keeps its element; swapping a plain child for a [Positioned] would
  /// remount it and replay its motion (and haptic) while it fades out.
  static Widget _stack(Widget? current, List<Widget> previous) => Stack(
    alignment: Alignment.topCenter,
    children: [
      for (final p in previous)
        Positioned(key: p.key, top: 0, left: 0, right: 0, child: p),
      if (current != null) Positioned(key: current.key, child: current),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final state = HomeStateService.select(widget.snapshot);
    const duration = AuroraAuditSetup.swap;
    return AnimatedSize(
      duration: _animated ? duration : AuroraAuditSetup.instant,
      curve: AuroraAuditSetup.swapCurve,
      alignment: Alignment.topCenter,
      child: AnimatedSwitcher(
        key: ValueKey<int>(_epoch),
        duration: duration,
        switchInCurve: AuroraAuditSetup.swapCurve,
        switchOutCurve: AuroraAuditSetup.swapCurve,
        layoutBuilder: _stack,
        child: KeyedSubtree(
          key: ValueKey<Object>(_layout),
          child: _body(state),
        ),
      ),
    );
  }
}
