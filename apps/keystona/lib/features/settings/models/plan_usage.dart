import '../../subscription/models/free_limits.dart';
import 'account_summary.dart';

/// Colour family of a usage line. The word always accompanies it.
enum UsageTone { cobalt, amber, coral, none }

/// "12 OF 25" for one capped thing on the Plan screen and the Hub card.
class PlanUsage {
  const PlanUsage({required this.used, required this.limit})
    : premiumOnly = false;

  /// A feature the free plan does not include at all (Smart scans).
  const PlanUsage.premiumOnly() : used = 0, limit = 0, premiumOnly = true;

  final int used;
  final int limit;
  final bool premiumOnly;

  bool get isAtLimit => !premiumOnly && used >= limit;

  /// 0..1, for the bar.
  double get fraction {
    if (premiumOnly || limit <= 0) return 0;
    return (used / limit).clamp(0.0, 1.0);
  }

  /// Cobalt below 80 %, amber from 80 %, coral at the limit.
  UsageTone get tone {
    if (premiumOnly) return UsageTone.none;
    if (isAtLimit) return UsageTone.coral;
    if (used >= limit * FreeLimits.warnShare) return UsageTone.amber;
    return UsageTone.cobalt;
  }

  /// The kit's mono line: `12 OF 25`, `2 OF 2 · AT LIMIT`, `PREMIUM ONLY`.
  String get label {
    if (premiumOnly) return 'PREMIUM ONLY';
    final base = '$used OF $limit';
    return isAtLimit ? '$base · AT LIMIT' : base;
  }

  static PlanUsage documents(AccountSummary s) =>
      PlanUsage(used: s.documentsCount, limit: FreeLimits.documents);

  static PlanUsage projects(AccountSummary s) =>
      PlanUsage(used: s.projectsCount, limit: FreeLimits.projects);

  static PlanUsage contacts(AccountSummary s) =>
      PlanUsage(used: s.emergencyContactsCount, limit: FreeLimits.contacts);

  /// Document, project and contact usage in the order the Plan screen draws.
  static List<PlanUsage> forPlan(AccountSummary s) => [
    documents(s),
    projects(s),
    contacts(s),
    const PlanUsage.premiumOnly(),
  ];

  /// True when any capped thing is full ("You're at the project limit").
  static bool anyAtLimit(AccountSummary s) =>
      documents(s).isAtLimit || projects(s).isAtLimit || contacts(s).isAtLimit;

  @override
  bool operator ==(Object other) =>
      other is PlanUsage &&
      other.used == used &&
      other.limit == limit &&
      other.premiumOnly == premiumOnly;

  @override
  int get hashCode => Object.hash(used, limit, premiumOnly);
}
