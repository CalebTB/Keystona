import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../theme/aurora_motion.dart';
import '../haptics.dart';
import '../motion_flags.dart';
import '../motion_prefs.dart';
import 'launch_frame.dart';
import 'launch_view.dart';

/// Plays A1 or A2 as a cover over [child] (the router), once per cold start.
///
/// [child] builds from frame 0 underneath; the gate never waits on it or on
/// session restore. [skip] (an Emergency start, R6) shows no cover at all.
class LaunchGate extends StatefulWidget {
  const LaunchGate({
    super.key,
    required this.child,
    required this.wordmark,
    this.tagline,
    this.skip = false,
  });

  final Widget child;
  final String wordmark;

  /// The line under the wordmark at the end of A1.
  final String? tagline;
  final bool skip;

  @override
  State<LaunchGate> createState() => _LaunchGateState();
}

class _LaunchGateState extends State<LaunchGate>
    with TickerProviderStateMixin {
  AnimationController? _controller;

  /// Watches frame intervals until the app's first heavy frames are over.
  Ticker? _settle;
  LaunchKind? _kind;
  bool _reduce = false;
  bool _done = false;
  bool _locked = false;
  bool _outerTick = false;
  bool _innerTick = false;

  @override
  void initState() {
    super.initState();
    _done = widget.skip;
    if (!_done) _decide();
  }

  Future<void> _decide() async {
    var seen = false;
    try {
      final prefs = await SharedPreferences.getInstance();
      seen = prefs.getBool(MotionPrefs.firstLaunchArchSeenKey) ?? false;
    } on Object {
      seen = true; // prefs unreadable: the short one, never block
    }
    if (!mounted) return;
    final settings = AuroraMotion.of(context);
    _reduce = !settings.animates(MotionGroup.arch);
    _kind = seen ? LaunchKind.everyDay : LaunchKind.firstLaunch;
    final c = AnimationController(
      vsync: this,
      duration: LaunchFrame.totalFor(_kind!, reduce: _reduce),
    )..addListener(_onTick)
      ..addStatusListener(_onStatus);
    setState(() => _controller = c);
    _startWhenSmooth(c);
  }

  /// Holds the still frame (the launch screen's) until a few frames in a row
  /// run on time, so the animation never starts inside the app's slow first
  /// frames and skips ahead. Capped, so a slow device still starts.
  void _startWhenSmooth(AnimationController c) {
    final cap = _kind == LaunchKind.firstLaunch
        ? AuroraMotionLaunch.settleCapFirstLaunch
        : AuroraMotionLaunch.settleCapEveryDay;
    Duration? last;
    var smooth = 0;
    final ticker = createTicker((elapsed) {
      final prev = last;
      last = elapsed;
      if (prev != null) {
        smooth = elapsed - prev <= AuroraMotionLaunch.settleFrame
            ? smooth + 1
            : 0;
      }
      if (smooth >= AuroraMotionLaunch.settleFrames || elapsed >= cap) {
        _settle?.stop();
        if (mounted && !c.isAnimating && !c.isCompleted) c.forward();
      }
    });
    _settle = ticker;
    ticker.start();
  }

  double get _ms {
    final c = _controller!;
    return c.value * c.duration!.inMilliseconds;
  }

  void _onTick() {
    if (!mounted || _reduce) return;
    final ms = _ms;
    final kind = _kind!;
    if (kind == LaunchKind.firstLaunch) {
      if (!_outerTick && ms >= AuroraMotionLaunch.buildToReal(AuroraMotionLaunch.outerTickMs)) {
        _outerTick = true;
        AuroraHaptics.light(context);
      }
      if (!_innerTick && ms >= AuroraMotionLaunch.buildToReal(AuroraMotionLaunch.innerTickMs)) {
        _innerTick = true;
        AuroraHaptics.light(context);
      }
    }
    final lock = LaunchFrame.lockMs(kind);
    if (!_locked && lock != null && ms >= lock) {
      _locked = true;
      kind == LaunchKind.firstLaunch
          ? AuroraHaptics.firm(context)
          : AuroraHaptics.success(context);
    }
  }

  void _onStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    _markSeen();
    if (mounted) setState(() => _done = true);
  }

  Future<void> _markSeen() async {
    if (_kind != LaunchKind.firstLaunch) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(MotionPrefs.firstLaunchArchSeenKey, true);
    } on Object {
      // Worst case A1 plays once more.
    }
  }

  /// O5: a tap skips A1 to its end.
  void _skip() {
    final c = _controller;
    if (c == null ||
        _kind != LaunchKind.firstLaunch ||
        !AuroraMotion.firstLaunchArchSkippable ||
        c.isCompleted) {
      return;
    }
    final settle = _reduce
        ? AuroraMotionLaunch.reduceOut.start
        : AuroraMotionLaunch.firstLaunchExit.start;
    _settle?.stop();
    final target = settle / c.duration!.inMilliseconds;
    if (c.value < target) c.forward(from: target);
  }

  @override
  void dispose() {
    _settle?.dispose();
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // One tree shape in every phase so the router child is never remounted.
    return AnimatedBuilder(
      animation: _controller ?? kAlwaysDismissedAnimation,
      child: widget.child,
      builder: (context, child) {
        final kind = _kind;
        // Before the prefs read lands: the launch screen's still frame.
        final frame = kind == null || _controller == null
            ? LaunchFrame.still
            : LaunchFrame.at(kind, _ms, reduce: _reduce);
        return Stack(
          children: [
            Positioned.fill(
              child: Transform.scale(scale: frame.homeScale, child: child),
            ),
            if (!_done)
              Positioned.fill(
                child: IgnorePointer(
                  ignoring: frame.ignorePointers,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: _skip,
                    child: LaunchCover(
                      frame: frame,
                      wordmark: widget.wordmark,
                      tagline: widget.tagline,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Plays A1 or A2 alone, for the motion gallery: [onDone] when it ends.
class LaunchPlayer extends StatefulWidget {
  const LaunchPlayer({
    super.key,
    required this.kind,
    required this.wordmark,
    required this.onDone,
    this.tagline,
    this.reduce = false,
  });

  final LaunchKind kind;
  final String wordmark;
  final String? tagline;
  final VoidCallback onDone;
  final bool reduce;

  @override
  State<LaunchPlayer> createState() => _LaunchPlayerState();
}

class _LaunchPlayerState extends State<LaunchPlayer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: LaunchFrame.totalFor(widget.kind, reduce: widget.reduce),
  );

  @override
  void initState() {
    super.initState();
    _c.addStatusListener((s) {
      if (s == AnimationStatus.completed) widget.onDone();
    });
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (mounted) _c.forward();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) => LaunchCover(
        frame: LaunchFrame.at(
          widget.kind,
          _c.value * _c.duration!.inMilliseconds,
          reduce: widget.reduce,
        ),
        wordmark: widget.wordmark,
        tagline: widget.tagline,
      ),
    );
  }
}
