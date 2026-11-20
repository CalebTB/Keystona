import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../theme/aurora_motion.dart';
import 'low_power.dart';
import 'motion_debug.dart';
import 'motion_flags.dart';

/// What every animation asks before it moves: Reduce Motion, Low Power Mode
/// and the kill-switch flag groups. Get it with `AuroraMotion.of(context)`.
///
/// This and [MotionScope] are the only code that reads
/// `MediaQuery.disableAnimationsOf`.
@immutable
class MotionSettings {
  const MotionSettings({
    this.reduceMotion = false,
    this.lowPower = false,
    this.disabledGroups = const <MotionGroup>{},
  });

  /// iOS Reduce Motion (or Android "remove animations"). Every animation
  /// becomes a [AuroraMotion.fade] crossfade; gesture-driven motion still
  /// tracks the finger (R8).
  final bool reduceMotion;

  /// iOS Low Power Mode. Loops pause; one-shots still play.
  final bool lowPower;

  /// Groups a flag has switched to the Reduce Motion path.
  final Set<MotionGroup> disabledGroups;

  bool groupEnabled(MotionGroup group) => !disabledGroups.contains(group);

  /// True when the full animation should play: Reduce Motion is off and, when
  /// [group] is given, its flag is on.
  bool animates([MotionGroup? group]) =>
      !reduceMotion && (group == null || groupEnabled(group));

  /// True when a looping animation should run: it is a full animation and
  /// Low Power Mode is off.
  bool loops([MotionGroup? group]) => animates(group) && !lowPower;

  /// The duration for something that can crossfade (opacity, colour): [full]
  /// normally, [AuroraMotion.fade] under Reduce Motion.
  Duration duration(Duration full, {MotionGroup? group}) =>
      animates(group) ? full : AuroraMotion.fade;

  /// The duration for something that cannot crossfade (rotation, size,
  /// travel): [full] normally, none under Reduce Motion.
  Duration jump(Duration full, {MotionGroup? group}) =>
      animates(group) ? full : Duration.zero;

  @override
  bool operator ==(Object other) =>
      other is MotionSettings &&
      other.reduceMotion == reduceMotion &&
      other.lowPower == lowPower &&
      setEquals(other.disabledGroups, disabledGroups);

  @override
  int get hashCode =>
      Object.hash(reduceMotion, lowPower, Object.hashAllUnordered(disabledGroups));
}

class _MotionInherited extends InheritedWidget {
  const _MotionInherited({required this.settings, required super.child});

  final MotionSettings settings;

  @override
  bool updateShouldNotify(_MotionInherited old) => settings != old.settings;
}

/// Provides [MotionSettings] to the tree. Sits above the router, below
/// `MaterialApp` (it needs `MediaQuery`).
///
/// Reads `MediaQuery.disableAnimationsOf`, the low-power state and the flags
/// provider, and re-queries low power when the app resumes. In debug builds
/// the Developer screen can override all three ([MotionDebug]).
class MotionScope extends ConsumerStatefulWidget {
  const MotionScope({super.key, required this.child});

  final Widget child;

  /// The settings for [context]. Without a scope above (a widget test that
  /// pumps a bare widget) it falls back to the platform's Reduce Motion
  /// setting with every flag on.
  static MotionSettings of(BuildContext context) {
    final inherited = context
        .dependOnInheritedWidgetOfExactType<_MotionInherited>();
    if (inherited != null) return inherited.settings;
    return MotionSettings(reduceMotion: MediaQuery.disableAnimationsOf(context));
  }

  @override
  ConsumerState<MotionScope> createState() => _MotionScopeState();
}

class _MotionScopeState extends ConsumerState<MotionScope>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(lowPowerProvider.notifier).refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    final flags = ref.watch(motionFlagsProvider);
    var reduce = MediaQuery.disableAnimationsOf(context);
    var lowPower = ref.watch(lowPowerProvider);
    final disabled = <MotionGroup>{
      for (final g in MotionGroup.values)
        if (!flags.isEnabled(g)) g,
    };
    if (kDebugMode) {
      final debug = ref.watch(motionDebugProvider);
      reduce = reduce || debug.reduceMotion;
      lowPower = lowPower || debug.lowPower;
      disabled.addAll(debug.disabledGroups);
    }
    return _MotionInherited(
      settings: MotionSettings(
        reduceMotion: reduce,
        lowPower: lowPower,
        disabledGroups: disabled,
      ),
      child: widget.child,
    );
  }
}
