import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/features/documents/providers/document_removal.dart';
import 'package:keystona/features/home/models/home_snapshot.dart';
import 'package:keystona/features/home/providers/home_provider.dart';
import 'package:keystona/features/home_profile/providers/appliances_provider.dart';
import 'package:keystona/features/home_profile/providers/system_repositories_provider.dart';
import 'package:keystona/features/home_profile/providers/systems_provider.dart';

import '../../support/home_fixtures.dart';
import '../home_profile/support/fake_systems.dart';
import '../home_profile/track_c/c_support.dart';

/// Counts how many times Home loaded its snapshot.
class _CountingHome extends HomeNotifier {
  _CountingHome(this.loads);

  final List<int> loads;

  @override
  Future<HomeSnapshot> build() async {
    loads.add(loads.length);
    return HomeFixtures.sparse();
  }
}

/// Finding 39: a write that changes a setup step must refresh Home, so the
/// "n of 4 done" count is not stale when the user comes back.
void main() {
  late List<int> loads;
  late FakeSystemsRepository systems;
  late FakeAppliancesRepository appliances;
  late ProviderContainer container;

  setUp(() async {
    loads = [];
    systems = FakeSystemsRepository([aSystem('s1')]);
    appliances = FakeAppliancesRepository(kitAppliances());
    container = ProviderContainer(
      overrides: [
        homeProvider.overrideWith(() => _CountingHome(loads)),
        systemsRepositoryProvider.overrideWithValue(systems),
        appliancesRepositoryProvider.overrideWithValue(appliances),
      ],
    );
    addTearDown(container.dispose);
    container.listen(homeProvider, (_, _) {});
    await container.read(homeProvider.future);
    expect(loads, hasLength(1));
  });

  Future<void> expectRefreshed(Future<void> Function() write) async {
    await write();
    await container.read(homeProvider.future);
    expect(loads.length, greaterThan(1), reason: 'Home was not reloaded');
  }

  test('adding a system reloads Home', () async {
    container.listen(systemsProvider, (_, _) {});
    await expectRefreshed(
      () => container.read(systemsProvider.notifier).addSystem({
        'name': 'Furnace',
      }),
    );
  });

  test('deleting a system reloads Home', () async {
    container.listen(systemsProvider, (_, _) {});
    await container.read(systemsProvider.future);
    await expectRefreshed(
      () => container.read(systemsProvider.notifier).deleteSystem('s1'),
    );
  });

  test('adding an appliance reloads Home', () async {
    container.listen(appliancesProvider, (_, _) {});
    await container.read(appliancesProvider.future);
    await expectRefreshed(
      () => container.read(appliancesProvider.notifier).addAppliance({
        'name': 'Dishwasher',
        'category': kitAppliances().first.category.value,
      }),
    );
  });

  test('a document save or delete (the list refresh) reloads Home', () async {
    await expectRefreshed(
      () async => invalidateDocumentLists(container.invalidate),
    );
  });
}
