import '../hub_copy.dart';
import '../models/emergency_hub_overview.dart';

/// The five-item "N of 5 ready" count: water, gas and electrical shutoffs set
/// up, at least one contact, at least one policy.
class HubReadiness {
  const HubReadiness({
    required this.water,
    required this.gas,
    required this.electrical,
    required this.contacts,
    required this.insurance,
    required this.hasShutoffRecord,
  });

  factory HubReadiness.of(EmergencyHubOverview o) => HubReadiness(
        water: o.shutoffFor('water')?.isComplete ?? false,
        gas: o.shutoffFor('gas')?.isComplete ?? false,
        electrical: o.shutoffFor('electrical')?.isComplete ?? false,
        contacts: o.totalContactCount > 0,
        insurance: o.policies.isNotEmpty,
        hasShutoffRecord: o.shutoffs.isNotEmpty,
      );

  /// Checks that make a home "ready": 3 shutoffs, a contact, a policy.
  static const total = 5;

  final bool water;
  final bool gas;
  final bool electrical;
  final bool contacts;
  final bool insurance;

  /// A shutoff row exists, even if it is not marked ready.
  final bool hasShutoffRecord;

  int get ready => [water, gas, electrical, contacts, insurance]
      .where((done) => done)
      .length;

  int get shutoffsReady =>
      [water, gas, electrical].where((done) => done).length;

  /// Nothing started: the Empty screen shows instead of the Hub.
  bool get isEmpty => ready == 0 && !hasShutoffRecord;

  /// The first unfinished item, in checklist order (water, gas, electrical,
  /// who to call, insurance). Null when all five are ready.
  HubNextStep? get next {
    if (!water) return HubNextStep.water;
    if (!gas) return HubNextStep.gas;
    if (!electrical) return HubNextStep.electrical;
    if (!contacts) return HubNextStep.contacts;
    if (!insurance) return HubNextStep.insurance;
    return null;
  }
}
