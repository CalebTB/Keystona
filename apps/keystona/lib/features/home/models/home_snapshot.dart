import 'package:freezed_annotation/freezed_annotation.dart';

import 'home_task.dart';

part 'home_snapshot.freezed.dart';
part 'home_snapshot.g.dart';

/// The four setup steps. Day one shows three (no [reminders]) until the first
/// system exists.
enum SetupStepId { systems, reminders, shutoffs, document }

/// Which urgent banner this is. The widget maps the kind to its route.
enum HomeBannerKind { insurance, emergency, freeze }

/// Coral left border for urgent, amber for a warning.
enum HomeBannerTone { urgent, warning }

/// What produced an insight (INS-001..007).
enum HomeInsightKind {
  lifespan,
  documents,
  seasonal,
  emergency,
  paused,
  warranty,
  celebration,
}

/// A row of "While you were away".
enum AwayKind { task, warranty, project }

/// Color family of the right-hand label of an away row.
enum AwayTone { urgent, ended, done }

/// Counts the setup steps, the "Your home" row and the insights read.
@freezed
abstract class HomeCounts with _$HomeCounts {
  const factory HomeCounts({
    @Default(0) int systems,
    @Default(0) int appliances,
    @Default(0) int documents,

    /// Utility types ('water', 'gas', 'electrical') whose shutoff is complete.
    @Default(<String>[]) List<String> shutoffsComplete,

    /// Systems and appliances in the aging band or worse (the "1 AGING" chip).
    @Default(0) int aging,

    /// Reminders the app suggested at setup ("WE SUGGESTED 24").
    @Default(0) int remindersSuggested,

    /// Up to two system names, for "FURNACE + WATER HEATER ADDED".
    @Default(<String>[]) List<String> systemNames,
  }) = _HomeCounts;

  factory HomeCounts.fromJson(Map<String, dynamic> json) =>
      _$HomeCountsFromJson(json);
}

/// Three-pillar score from `get_home_score_breakdown`.
@freezed
abstract class HomeScore with _$HomeScore {
  const factory HomeScore({
    @Default(0) int composite,
    @Default(0) int maint,
    @Default(0) int docs,
    @Default(0) int emerg,

    /// Change over 30 days; null for the first 30 days.
    int? trendDelta,

    /// Day number of the home (day 1 is the day it was added).
    @Default(1) int propertyAgeDays,

    /// True for the first 30 days: the number shows as a dash.
    @Default(true) bool withheld,
  }) = _HomeScore;

  factory HomeScore.fromJson(Map<String, dynamic> json) =>
      _$HomeScoreFromJson(json);
}

/// One row of the setup checklist, with its copy already worked out by
/// `SetupStepsService`.
@freezed
abstract class SetupStep with _$SetupStep {
  const factory SetupStep({
    required SetupStepId id,
    required String title,

    /// Mono meta under the title (uppercase).
    required String meta,

    /// The "NEXT · ..." line of the one-line card (uppercase, no prefix).
    required String nextLine,
    required int minutes,
    @Default(false) bool done,

    /// 0..1; partly done steps (1 of 3 shutoffs) draw a part ring.
    @Default(0) double progress,
  }) = _SetupStep;

  factory SetupStep.fromJson(Map<String, dynamic> json) =>
      _$SetupStepFromJson(json);
}

/// A banner under the hero (insurance, emergency info, freeze).
@freezed
abstract class HomeBanner with _$HomeBanner {
  const factory HomeBanner({
    /// Stable id, used to hide it for the session.
    required String id,
    required HomeBannerKind kind,
    required HomeBannerTone tone,

    /// Mono eyebrow ("RENEWS TOMORROW").
    required String eyebrow,
    required String title,
    required String detail,
  }) = _HomeBanner;

  factory HomeBanner.fromJson(Map<String, dynamic> json) =>
      _$HomeBannerFromJson(json);
}

/// A card in the Insights tab.
@freezed
abstract class HomeInsight with _$HomeInsight {
  const factory HomeInsight({
    required String id,
    required HomeInsightKind kind,

    /// Mono eyebrow ("DUE SOON").
    required String eyebrow,
    required String title,
    required String detail,

    /// System, appliance or document the card opens; null opens the
    /// feature's list.
    String? refId,
  }) = _HomeInsight;

  factory HomeInsight.fromJson(Map<String, dynamic> json) =>
      _$HomeInsightFromJson(json);
}

/// A row of "While you were away".
@freezed
abstract class AwayItem with _$AwayItem {
  const factory AwayItem({
    required String id,
    required AwayKind kind,
    required AwayTone tone,
    required String title,

    /// Mono meta ("CAME DUE NOV 1 · 45 MIN").
    required String detail,

    /// Right-hand label ("41 DAYS", "ENDED", "DONE").
    required String trailing,
    required DateTime occurredOn,
  }) = _AwayItem;

  factory AwayItem.fromJson(Map<String, dynamic> json) =>
      _$AwayItemFromJson(json);
}

/// Everything the Home tab needs, loaded in one pass. Cached as JSON for
/// offline use.
@freezed
abstract class HomeSnapshot with _$HomeSnapshot {
  const factory HomeSnapshot({
    required String firstName,
    required DateTime now,

    /// Null when the user has no property yet.
    String? propertyId,

    /// First address line ("1428 Elm Hollow").
    String? address,
    @Default(HomeCounts()) HomeCounts counts,
    @Default(HomeScore()) HomeScore score,
    @Default(<SetupStep>[]) List<SetupStep> setupSteps,
    @Default(false) bool setupHidden,

    /// Open overdue tasks, most overdue first.
    @Default(<HomeTask>[]) List<HomeTask> overdue,

    /// Next tasks due within 30 days, soonest first (the rows shown).
    @Default(<HomeTask>[]) List<HomeTask> upcoming,

    /// All tasks due within 30 days (the tab count, "See all N tasks").
    @Default(0) int upcomingCount,

    /// Newest finished tasks of the last 30 days (the rows shown).
    @Default(<HomeDoneTask>[]) List<HomeDoneTask> done,

    /// All tasks finished in the last 30 days (the tab count).
    @Default(0) int doneCount,
    @Default(<HomeInsight>[]) List<HomeInsight> insights,
    @Default(<HomeBanner>[]) List<HomeBanner> banners,
    @Default(<AwayItem>[]) List<AwayItem> away,

    /// Last time the app was opened, before this session.
    DateTime? lastAppOpen,
    String? activeProjectName,
    int? activeProjectPercent,

    /// 'spring' | 'summer' | 'fall' | 'winter' and the open tasks of it.
    String? seasonName,
    @Default(0) int seasonTaskCount,

    /// The next-most-urgent item that is not a banner ("Insurance renews in
    /// 9 days"), shown as "1 more · ..." under "Do this next".
    String? moreLabel,

    /// Connectivity overlay, set by the provider (never by the repository).
    @Default(true) bool online,

    /// When this data was loaded from the server (the offline banner).
    DateTime? lastSynced,
  }) = _HomeSnapshot;

  factory HomeSnapshot.fromJson(Map<String, dynamic> json) =>
      _$HomeSnapshotFromJson(json);
}
