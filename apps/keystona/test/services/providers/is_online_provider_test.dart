import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/dev/dev_switches.dart';
import 'package:keystona/services/connectivity_service.dart';
import 'package:keystona/services/providers/service_providers.dart';

/// The platform stream only emits on a CHANGE, like the real plugin.
class _FakeConnectivity implements Connectivity {
  _FakeConnectivity(this.current);

  List<ConnectivityResult> current;
  final changes = StreamController<List<ConnectivityResult>>.broadcast();

  @override
  Future<List<ConnectivityResult>> checkConnectivity() async => current;

  @override
  Stream<List<ConnectivityResult>> get onConnectivityChanged => changes.stream;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> _settle() =>
    Future<void>.delayed(const Duration(milliseconds: 20));

void main() {
  late _FakeConnectivity fake;

  ProviderContainer make() {
    final container = ProviderContainer(
      overrides: [
        connectivityServiceProvider.overrideWithValue(
          ConnectivityService(connectivity: fake),
        ),
      ],
    );
    addTearDown(container.dispose);
    addTearDown(fake.changes.close);
    return container;
  }

  test('reports the current state on subscribe, before any change', () async {
    fake = _FakeConnectivity([ConnectivityResult.wifi]);
    final container = make();
    container.listen(isOnlineProvider, (_, _) {});
    await _settle();
    expect(container.read(isOnlineProvider).value, isTrue);
  });

  test('an app launched with no network reads offline', () async {
    fake = _FakeConnectivity([ConnectivityResult.none]);
    final container = make();
    container.listen(isOnlineProvider, (_, _) {});
    await _settle();
    expect(container.read(isOnlineProvider).value, isFalse);
  });

  test('follows real changes after the first value', () async {
    fake = _FakeConnectivity([ConnectivityResult.none]);
    final container = make();
    container.listen(isOnlineProvider, (_, _) {});
    await _settle();
    fake.changes.add([ConnectivityResult.mobile]);
    await _settle();
    expect(container.read(isOnlineProvider).value, isTrue);
  });

  test('Force offline off reports the real state at once', () async {
    fake = _FakeConnectivity([ConnectivityResult.wifi]);
    final container = make();
    container.listen(isOnlineProvider, (_, _) {});
    await _settle();
    container.read(devSwitchesProvider.notifier).setForceOffline(true);
    await _settle();
    expect(container.read(isOnlineProvider).value, isFalse);
    container.read(devSwitchesProvider.notifier).setForceOffline(false);
    await _settle();
    // No change event ever fires on the platform stream.
    expect(container.read(isOnlineProvider).value, isTrue);
  });
}
