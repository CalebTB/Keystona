import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/features/home/services/time_zone_sync.dart';

class _Device implements DeviceTimeZoneSource {
  _Device(this.zone);
  final String zone;
  @override
  Future<String> current() async => zone;
}

class _Store implements ProfileTimeZoneStore {
  _Store(this.value);
  String? value;
  int writes = 0;
  @override
  Future<String?> stored() async => value;
  @override
  Future<void> save(String zone) async {
    writes++;
    value = zone;
  }
}

void main() {
  test('writes the device zone when it differs', () async {
    final store = _Store('America/Chicago');
    final wrote = await TimeZoneSync(
      device: _Device('America/New_York'),
      store: store,
    ).sync();
    expect(wrote, isTrue);
    expect(store.value, 'America/New_York');
  });

  test('an unchanged zone does not write', () async {
    final store = _Store('America/New_York');
    final wrote = await TimeZoneSync(
      device: _Device('America/New_York'),
      store: store,
    ).sync();
    expect(wrote, isFalse);
    expect(store.writes, 0);
  });

  test('a missing stored zone is filled in', () async {
    final store = _Store(null);
    await TimeZoneSync(device: _Device('Europe/London'), store: store).sync();
    expect(store.value, 'Europe/London');
  });

  test('an empty device zone writes nothing', () async {
    final store = _Store('America/Chicago');
    await TimeZoneSync(device: _Device(' '), store: store).sync();
    expect(store.writes, 0);
  });
}
