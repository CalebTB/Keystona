import '../models/home_snapshot.dart';
import 'home_format.dart';

/// Which Home layout a snapshot renders. Offline is NOT a value: it is an
/// overlay (`snapshot.online == false`) on whichever data state applies, see
/// [HomeStateService.isOffline].
enum HomeState {
  /// Day one: nothing added yet (kit 2.1).
  emptyPlain,

  /// Setup under way, more than two steps left (kit 2.24).
  midSetup,

  /// One or two steps left (kit 2.25).
  sparse,

  /// The tabbed main screen; one overdue task shows as "Do this next".
  healthy,

  /// Overdue work and a score of 40 to 70 (kit 2.26).
  needsAttention,

  /// Score under 40 with overdue work (kit 2.27).
  atRisk,

  /// 30+ days away (kit 2.28).
  returning,
}

/// Picks the Home layout. Pure; first match wins (preflight 5.2).
abstract final class HomeStateService {
  /// Days away before "Welcome back" shows.
  static const int returningAfterDays = 30;

  /// Score below which the home is "at risk".
  static const int atRiskBelow = 40;

  /// Highest score that still counts as "needs attention" with one overdue.
  static const int needsAttentionUpTo = 70;

  /// Setup steps left at or under which the one-line card shows.
  static const int sparseStepsLeft = 2;

  static bool isOffline(HomeSnapshot s) => !s.online;

  /// True while the setup guide is on screen (not hidden, not finished).
  static bool setupActive(HomeSnapshot s) => !s.setupHidden && stepsLeft(s) > 0;

  static int stepsLeft(HomeSnapshot s) =>
      s.setupSteps.where((x) => !x.done).length;

  static HomeState select(HomeSnapshot s) {
    final active = setupActive(s);
    final last = s.lastAppOpen;
    if (!active &&
        s.propertyId != null &&
        last != null &&
        HomeFormat.daysBetween(last, s.now) > returningAfterDays) {
      return HomeState.returning;
    }
    final c = s.counts;
    if (!s.setupHidden &&
        c.systems + c.appliances == 0 &&
        c.documents == 0 &&
        c.shutoffsComplete.isEmpty) {
      return HomeState.emptyPlain;
    }
    if (active) {
      return stepsLeft(s) > sparseStepsLeft
          ? HomeState.midSetup
          : HomeState.sparse;
    }
    final scored = !s.score.withheld;
    final overdue = s.overdue.length;
    if (scored && s.score.composite < atRiskBelow && overdue >= 1) {
      return HomeState.atRisk;
    }
    if (overdue >= 2 ||
        (scored && s.score.composite <= needsAttentionUpTo && overdue >= 1)) {
      return HomeState.needsAttention;
    }
    return HomeState.healthy;
  }
}
