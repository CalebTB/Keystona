import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'motion_flags.dart';

part 'motion_debug.g.dart';

/// Debug-only overrides the Developer screen sets: force Reduce Motion, force
/// Low Power Mode, drop flag groups. `MotionScope` applies them only when
/// `kDebugMode`, so they have no effect in a release build.
@immutable
class MotionDebugState {
  const MotionDebugState({
    this.reduceMotion = false,
    this.lowPower = false,
    this.disabledGroups = const <MotionGroup>{},
  });

  final bool reduceMotion;
  final bool lowPower;
  final Set<MotionGroup> disabledGroups;

  MotionDebugState copyWith({
    bool? reduceMotion,
    bool? lowPower,
    Set<MotionGroup>? disabledGroups,
  }) => MotionDebugState(
    reduceMotion: reduceMotion ?? this.reduceMotion,
    lowPower: lowPower ?? this.lowPower,
    disabledGroups: disabledGroups ?? this.disabledGroups,
  );
}

@riverpod
class MotionDebug extends _$MotionDebug {
  @override
  MotionDebugState build() => const MotionDebugState();

  void setReduceMotion(bool value) =>
      state = state.copyWith(reduceMotion: value);

  void setLowPower(bool value) => state = state.copyWith(lowPower: value);

  void setGroup(MotionGroup group, {required bool enabled}) {
    final next = {...state.disabledGroups};
    enabled ? next.remove(group) : next.add(group);
    state = state.copyWith(disabledGroups: next);
  }

  void reset() => state = const MotionDebugState();
}
