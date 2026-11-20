import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'dev_switches.g.dart';

/// Which write a debug build can be told to fail.
enum DevFailure { save, upload }

/// Debug-only switches (Settings, Developer). Every read is guarded by
/// `kDebugMode`, so in a release build they are always off.
@immutable
class DevSwitchesState {
  const DevSwitchesState({
    this.forceOffline = false,
    this.failNextSave = false,
    this.failNextUpload = false,
  });

  /// `isOnlineProvider` reports offline while this is on.
  final bool forceOffline;

  /// The next save fails once (see [DevSwitches.consumeFailure]).
  final bool failNextSave;

  /// The next upload fails once.
  final bool failNextUpload;

  DevSwitchesState copyWith({
    bool? forceOffline,
    bool? failNextSave,
    bool? failNextUpload,
  }) => DevSwitchesState(
    forceOffline: forceOffline ?? this.forceOffline,
    failNextSave: failNextSave ?? this.failNextSave,
    failNextUpload: failNextUpload ?? this.failNextUpload,
  );
}

/// The debug switches.
///
/// **Hook for P2 and P4.** `SaveButton`'s save flow (P2) and the upload path
/// (P4) call this just before the real write:
///
/// ```dart
/// if (ref.read(devSwitchesProvider.notifier)
///     .consumeFailure(DevFailure.save)) {
///   throw const DevInducedFailure();
/// }
/// ```
///
/// It returns true once, then clears itself, and is always false in release.
/// Nothing reads it yet.
@Riverpod(keepAlive: true)
class DevSwitches extends _$DevSwitches {
  @override
  DevSwitchesState build() => const DevSwitchesState();

  void setForceOffline(bool value) =>
      state = state.copyWith(forceOffline: value);

  void arm(DevFailure kind, {required bool armed}) => state = switch (kind) {
    DevFailure.save => state.copyWith(failNextSave: armed),
    DevFailure.upload => state.copyWith(failNextUpload: armed),
  };

  /// True once if [kind] is armed, then disarms it. False in release builds.
  bool consumeFailure(DevFailure kind) {
    if (!kDebugMode) return false;
    final armed = switch (kind) {
      DevFailure.save => state.failNextSave,
      DevFailure.upload => state.failNextUpload,
    };
    if (armed) arm(kind, armed: false);
    return armed;
  }
}

/// Thrown by a save or upload that a debug switch told to fail.
class DevInducedFailure implements Exception {
  const DevInducedFailure();

  @override
  String toString() => 'DevInducedFailure (debug switch)';
}

/// Whether `isOnlineProvider` should report offline. Always false in release.
@riverpod
bool devForceOffline(Ref ref) =>
    kDebugMode && ref.watch(devSwitchesProvider).forceOffline;
