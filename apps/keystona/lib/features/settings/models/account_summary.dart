import 'package:freezed_annotation/freezed_annotation.dart';

part 'account_summary.freezed.dart';
part 'account_summary.g.dart';

/// Counts and plan facts from `get_account_summary()`: one round trip for the
/// Hub, Plan, Export and Delete screens.
@freezed
abstract class AccountSummary with _$AccountSummary {
  const AccountSummary._();

  const factory AccountSummary({
    @Default(0) int documentsCount,
    @Default(0) int documentsBytes,
    @Default(0) int projectsCount,
    @Default(0) double projectsActualSpent,
    @Default(0) int emergencyContactsCount,
    @Default(0) int pinnedContactsCount,

    /// Tasks with reminders turned off.
    @Default(0) int remindersOffCount,
    @Default(0) int taskCompletionsCount,
    @Default(0) int systemsCount,
    @Default(0) int appliancesCount,
    int? yearBuilt,

    /// `free | premium | family`, as written by the subscription webhook.
    @Default('free') String subscriptionTier,

    /// `trial | normal` when known.
    String? subscriptionPeriod,
    DateTime? subscriptionExpiresAt,
    DateTime? trialEndsAt,

    /// `active | deactivated | pending_deletion`.
    @Default('active') String accountStatus,
    DateTime? deletionScheduledAt,
  }) = _AccountSummary;

  factory AccountSummary.fromJson(Map<String, dynamic> json) =>
      _$AccountSummaryFromJson(json);

  bool get isPendingDeletion => accountStatus == 'pending_deletion';

  /// Systems plus appliances ("9 SYSTEMS + AGES").
  int get itemsCount => systemsCount + appliancesCount;
}
