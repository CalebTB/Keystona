import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/dev/dev_switches.dart';
import 'package:keystona/services/connectivity_service.dart';
import 'package:keystona/services/providers/service_providers.dart';

class _OnlineConnectivity extends ConnectivityService {
  @override
  Stream<bool> get isOnlineStream => Stream<bool>.value(true);
}

void main() {
  ProviderContainer make() {
    final c = ProviderContainer(
      overrides: [
        connectivityServiceProvider.overrideWithValue(_OnlineConnectivity()),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  test('isOnlineProvider follows the connection by default', () async {
    final c = make();
    c.listen(isOnlineProvider, (_, _) {});
    expect(await c.read(isOnlineProvider.future), isTrue);
  });

  test('Force offline makes isOnlineProvider report offline, and back', () async {
    final c = make();
    c.listen(isOnlineProvider, (_, _) {});
    c.read(devSwitchesProvider.notifier).setForceOffline(true);
    expect(await c.read(isOnlineProvider.future), isFalse);
    c.read(devSwitchesProvider.notifier).setForceOffline(false);
    expect(await c.read(isOnlineProvider.future), isTrue);
  });

  test('a save or upload failure fires once, then clears itself', () {
    final c = make();
    final switches = c.read(devSwitchesProvider.notifier);
    expect(switches.consumeFailure(DevFailure.save), isFalse);

    switches.arm(DevFailure.save, armed: true);
    expect(switches.consumeFailure(DevFailure.upload), isFalse);
    expect(switches.consumeFailure(DevFailure.save), isTrue);
    expect(switches.consumeFailure(DevFailure.save), isFalse);

    switches.arm(DevFailure.upload, armed: true);
    expect(switches.consumeFailure(DevFailure.upload), isTrue);
    expect(c.read(devSwitchesProvider).failNextUpload, isFalse);
  });
}
