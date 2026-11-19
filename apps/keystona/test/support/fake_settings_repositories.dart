import 'dart:async';

import 'package:keystona/features/settings/models/account_summary.dart';
import 'package:keystona/features/settings/models/data_export_request.dart';
import 'package:keystona/features/settings/repositories/account_repository.dart';
import 'package:keystona/features/subscription/models/subscription_state.dart';
import 'package:keystona/features/subscription/repositories/subscription_repository.dart';
import 'package:keystona/features/subscription/services/revenuecat_identity.dart';

import 'settings_fixtures.dart';

/// In-memory [AccountRepository]. Set [summaryValue], read the counters,
/// set [failWith] to make every call throw. Override
/// `accountRepositoryProvider` with it.
class FakeAccountRepository implements AccountRepository {
  FakeAccountRepository([AccountSummary? summary])
    : summaryValue = summary ?? SettingsFixtures.free;

  AccountSummary summaryValue;
  DataExportRequest? export;
  Object? failWith;

  /// What `cancelDeletion()` answers.
  bool cancelRestores = false;

  int summaryCalls = 0;
  int cancelDeletionCalls = 0;
  int requestDeletionCalls = 0;
  int signOutCalls = 0;
  int signOutEverywhereCalls = 0;
  int signOutOthersCalls = 0;
  final List<String> names = [];
  final List<ExportKind> exportKinds = [];
  final List<({String current, String next})> passwordChanges = [];

  void _check() {
    final error = failWith;
    if (error != null) throw error;
  }

  @override
  Future<AccountSummary> summary() async {
    _check();
    summaryCalls++;
    return summaryValue;
  }

  @override
  Future<void> updateName(String name) async {
    _check();
    names.add(name);
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    _check();
    passwordChanges.add((current: currentPassword, next: newPassword));
  }

  @override
  Future<DateTime> requestDeletion() async {
    _check();
    requestDeletionCalls++;
    return DateTime(2026, 11, 4);
  }

  @override
  Future<bool> cancelDeletion() async {
    _check();
    cancelDeletionCalls++;
    return cancelRestores;
  }

  @override
  Future<DataExportRequest> requestExport(ExportKind kind) async {
    _check();
    exportKinds.add(kind);
    return export = DataExportRequest(
      id: 'export-1',
      status: ExportStatus.requested,
      kind: kind,
      requestedAt: SettingsFixtures.today,
    );
  }

  @override
  Future<DataExportRequest?> latestExport() async {
    _check();
    return export;
  }

  @override
  Future<void> signOut({bool everywhere = false}) async {
    _check();
    signOutCalls++;
    if (everywhere) signOutEverywhereCalls++;
  }

  @override
  Future<void> signOutOtherDevices() async {
    _check();
    signOutOthersCalls++;
  }
}

/// In-memory [SubscriptionRepository]. Override
/// `subscriptionRepositoryProvider` with it.
class FakeSubscriptionRepository implements SubscriptionRepository {
  FakeSubscriptionRepository({
    SubscriptionState state = SubscriptionState.free,
    this.offerValue = SettingsFixtures.offer,
  }) : _state = state;

  SubscriptionState _state;
  PaywallOffer offerValue;
  Object? failWith;
  PurchaseOutcome purchaseOutcome = PurchaseOutcome.purchased;
  bool restoreResult = true;
  bool trialOk = true;

  final StreamController<SubscriptionState> _changes =
      StreamController<SubscriptionState>.broadcast();

  final List<PlanChoice> purchases = [];
  int restoreCalls = 0;
  int manageCalls = 0;
  int syncCalls = 0;

  /// Pushes a new state to listeners (a purchase or renewal elsewhere).
  void emit(SubscriptionState state) {
    _state = state;
    _changes.add(state);
  }

  void _check() {
    final error = failWith;
    if (error != null) throw error;
  }

  @override
  Stream<SubscriptionState> watch() async* {
    yield _state;
    yield* _changes.stream;
  }

  @override
  Future<PaywallOffer> offer() async {
    _check();
    return offerValue;
  }

  @override
  Future<PurchaseOutcome> purchase(PlanChoice plan) async {
    _check();
    purchases.add(plan);
    if (purchaseOutcome == PurchaseOutcome.purchased) {
      emit(SettingsFixtures.storeTrialDay4);
      syncCalls++;
    }
    return purchaseOutcome;
  }

  @override
  Future<bool> restore() async {
    _check();
    restoreCalls++;
    if (restoreResult) syncCalls++;
    return restoreResult;
  }

  @override
  Future<void> manage() async {
    _check();
    manageCalls++;
  }

  @override
  Future<bool> syncServer() async {
    syncCalls++;
    return true;
  }

  @override
  Future<bool> trialEligible() async => trialOk;
}

/// Records RevenueCat identity calls. [anonymous] is what `isAnonymous`
/// answers; [failLogOutWhenAnonymous] mimics the SDK throwing on log-out.
class FakePurchasesGateway implements PurchasesGateway {
  final List<String> calls = [];
  bool anonymous = true;
  bool failLogOutWhenAnonymous = true;
  Object? failLogInWith;

  @override
  Future<void> logIn(String appUserId) async {
    calls.add('logIn:$appUserId');
    final error = failLogInWith;
    if (error != null) throw error;
    anonymous = false;
  }

  @override
  Future<void> logOut() async {
    calls.add('logOut');
    if (anonymous && failLogOutWhenAnonymous) {
      throw StateError('anonymous user cannot log out');
    }
    anonymous = true;
  }

  @override
  Future<bool> isAnonymous() async => anonymous;
}
