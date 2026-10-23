import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'online_status_provider.g.dart';

/// Whether the device has a network connection. Contacts are read-only
/// offline: write actions check this and show a snackbar instead.
///
/// Starts `true` (optimistic) and corrects itself after the first check.
@riverpod
class OnlineStatus extends _$OnlineStatus {
  @override
  bool build() {
    final connectivity = Connectivity();
    var disposed = false;
    final sub = connectivity.onConnectivityChanged.listen(_apply);
    ref.onDispose(() {
      disposed = true;
      sub.cancel();
    });
    connectivity.checkConnectivity().then((results) {
      if (!disposed) _apply(results);
    });
    return true;
  }

  void _apply(List<ConnectivityResult> results) {
    state = results.any((r) => r != ConnectivityResult.none);
  }
}
