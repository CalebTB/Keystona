import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/home_snapshot.dart';
import 'home_user_provider.dart';

part 'home_session_provider.g.dart';

/// "While you were away" as it was when the app opened. The server forgets
/// it as soon as `last_app_open` is written, so the session keeps it until
/// the user has seen it.
class HomeAwayBaseline {
  const HomeAwayBaseline({required this.lastOpen, required this.items});

  final DateTime lastOpen;
  final List<AwayItem> items;
}

/// What lasts for one app session on Home: hidden banners, the away list, and
/// whether `last_app_open` was written, and which setup steps played their
/// motion. In memory only, per signed-in user.
class HomeSession {
  const HomeSession({
    this.hiddenBannerIds = const {},
    this.awayBaseline,
    this.awaySeen = false,
    this.appOpenRecorded = false,
    this.playedSetupSteps = const {},
  });

  final Set<String> hiddenBannerIds;
  final HomeAwayBaseline? awayBaseline;
  final bool awaySeen;
  final bool appOpenRecorded;

  /// Setup steps whose "finished" motion already played (once per step).
  final Set<SetupStepId> playedSetupSteps;

  HomeSession copyWith({
    Set<String>? hiddenBannerIds,
    HomeAwayBaseline? awayBaseline,
    bool? awaySeen,
    bool? appOpenRecorded,
    Set<SetupStepId>? playedSetupSteps,
  }) => HomeSession(
    hiddenBannerIds: hiddenBannerIds ?? this.hiddenBannerIds,
    awayBaseline: awayBaseline ?? this.awayBaseline,
    awaySeen: awaySeen ?? this.awaySeen,
    appOpenRecorded: appOpenRecorded ?? this.appOpenRecorded,
    playedSetupSteps: playedSetupSteps ?? this.playedSetupSteps,
  );
}

/// Session state of the Home tab. Kept alive (it must outlive tab switches),
/// and rebuilt empty when the signed-in user changes, which also wipes the
/// previous user's offline data. Listed in tool/keepalive_allowlist.txt.
@Riverpod(keepAlive: true)
class HomeSessionNotifier extends _$HomeSessionNotifier {
  /// The user this session belongs to (the notifier outlives rebuilds).
  String? _user;

  @override
  HomeSession build() {
    final user = ref.watch(homeUserIdProvider);
    final previous = _user;
    _user = user;
    if (previous != null && previous != user) clearHomeLocalData(previous);
    return const HomeSession();
  }

  /// "x" on a banner: hidden until the app restarts.
  void hideBanner(String id) {
    state = state.copyWith(hiddenBannerIds: {...state.hiddenBannerIds, id});
  }

  /// Remembers the first away list of the session (only when there is one).
  void captureAway(DateTime lastOpen, List<AwayItem> items) {
    if (state.awayBaseline != null || items.isEmpty) return;
    state = state.copyWith(
      awayBaseline: HomeAwayBaseline(lastOpen: lastOpen, items: items),
    );
  }

  /// The user acted on "While you were away" (Catch up): it stops showing.
  void markAwaySeen() => state = state.copyWith(awaySeen: true);

  /// The A8 motion played for [steps]; it does not play for them again.
  void markSetupStepsPlayed(Set<SetupStepId> steps) => state = state.copyWith(
    playedSetupSteps: {...state.playedSetupSteps, ...steps},
  );

  void markAppOpenRecorded() => state = state.copyWith(appOpenRecorded: true);
}
