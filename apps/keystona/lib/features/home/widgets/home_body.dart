import 'package:flutter/widgets.dart';

import '../models/home_snapshot.dart';
import '../services/home_state_service.dart';
import 'away/home_returning_body.dart';
import 'healthy/home_healthy_body.dart';
import 'overdue/home_at_risk_body.dart';
import 'overdue/home_needs_attention_body.dart';
import 'setup/home_empty_plain_body.dart';
import 'setup/home_mid_setup_body.dart';
import 'setup/home_sparse_body.dart';

/// Picks the body for the snapshot's state. Offline is not a state: each body
/// reads `snapshot.online`.
class HomeBody extends StatelessWidget {
  const HomeBody({super.key, required this.snapshot});

  final HomeSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    return switch (HomeStateService.select(snapshot)) {
      HomeState.emptyPlain => HomeEmptyPlainBody(snapshot: snapshot),
      HomeState.midSetup => HomeMidSetupBody(snapshot: snapshot),
      HomeState.sparse => HomeSparseBody(snapshot: snapshot),
      HomeState.healthy => HomeHealthyBody(snapshot: snapshot),
      HomeState.needsAttention => HomeNeedsAttentionBody(snapshot: snapshot),
      HomeState.atRisk => HomeAtRiskBody(snapshot: snapshot),
      HomeState.returning => HomeReturningBody(snapshot: snapshot),
    };
  }
}
