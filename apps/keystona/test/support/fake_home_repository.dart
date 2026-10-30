import 'package:keystona/features/home/models/home_snapshot.dart';
import 'package:keystona/features/home/repositories/home_repository.dart';

/// In-memory [HomeRepository] for tests. Set [snapshot], read the counters to
/// assert on writes, set [failWith] to make every call throw. Override
/// `homeRepositoryProvider` with it.
class FakeHomeRepository implements HomeRepository {
  FakeHomeRepository(this.snapshot);

  HomeSnapshot snapshot;
  Object? failWith;

  int loads = 0;
  int appOpenedCalls = 0;
  int hideSetupGuideCalls = 0;
  int remindersReviewedCalls = 0;

  void _check() {
    final error = failWith;
    if (error != null) throw error;
  }

  @override
  Future<HomeSnapshot> loadSnapshot() async {
    _check();
    loads++;
    return snapshot;
  }

  @override
  Future<void> markAppOpened() async {
    _check();
    appOpenedCalls++;
  }

  @override
  Future<void> hideSetupGuide() async {
    _check();
    hideSetupGuideCalls++;
    snapshot = snapshot.copyWith(setupHidden: true);
  }

  @override
  Future<void> markRemindersReviewed() async {
    _check();
    remindersReviewedCalls++;
  }
}
