import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'emergency_connectivity.g.dart';

/// What the Emergency offline layer needs from the network: a one-off check
/// and a stream of changes. Tests pass a fake.
abstract interface class EmergencyConnectivity {
  Future<bool> isOnline();

  /// Emits whenever the device goes online or offline.
  Stream<bool> get changes;
}

/// [EmergencyConnectivity] on connectivity_plus.
class PlatformEmergencyConnectivity implements EmergencyConnectivity {
  PlatformEmergencyConnectivity([Connectivity? connectivity])
      : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  static bool _connected(List<ConnectivityResult> results) =>
      results.any((r) => r != ConnectivityResult.none);

  @override
  Future<bool> isOnline() async =>
      _connected(await _connectivity.checkConnectivity());

  @override
  Stream<bool> get changes =>
      _connectivity.onConnectivityChanged.map(_connected);
}

@Riverpod(keepAlive: true)
EmergencyConnectivity emergencyConnectivity(Ref ref) =>
    PlatformEmergencyConnectivity();

/// Live online/offline signal for Emergency screens. Write actions check it
/// and show "needs a connection" instead of failing. Defaults to online while
/// the first reading is pending.
@riverpod
Stream<bool> emergencyOnline(Ref ref) async* {
  final source = ref.watch(emergencyConnectivityProvider);
  yield await source.isOnline();
  yield* source.changes;
}
