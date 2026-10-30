import '../models/home_snapshot.dart';
import 'home_season.dart';
import 'setup_steps_service.dart';

/// A system or appliance read against its expected life.
class LifespanInsightItem {
  const LifespanInsightItem({
    required this.id,
    required this.name,
    required this.ageYears,
    required this.lifeYears,
  });

  final String id;
  final String name;
  final int ageYears;
  final int lifeYears;

  double get used => lifeYears <= 0 ? 0 : ageYears / lifeYears;
}

/// A warranty with days left.
class WarrantyInsightItem {
  const WarrantyInsightItem({
    required this.id,
    required this.name,
    required this.daysLeft,
  });

  final String id;
  final String name;
  final int daysLeft;
}

/// Everything the rules read. Built by the repository, plain data.
class InsightInputs {
  const InsightInputs({
    this.lifespan = const [],
    this.expiringDocuments = 0,
    this.seasonName,
    this.seasonDone = 0,
    this.seasonTotal = 0,
    this.emergScore = 100,
    this.shutoffsComplete = const [],
    this.hasTasks = false,
    this.propertyAgeDays = 0,
    this.daysSinceLastCompletion,
    this.doneThisWeek = 0,
    this.warranties = const [],
  });

  final List<LifespanInsightItem> lifespan;

  /// Documents expiring within [InsightsService.documentDays].
  final int expiringDocuments;
  final String? seasonName;
  final int seasonDone;
  final int seasonTotal;
  final int emergScore;
  final List<String> shutoffsComplete;
  final bool hasTasks;
  final int propertyAgeDays;

  /// Days since the newest completion; null when none ever.
  final int? daysSinceLastCompletion;
  final int doneThisWeek;
  final List<WarrantyInsightItem> warranties;
}

/// Insights engine v1 (D13, INS-001..007). Pure; kit copy, spec priority,
/// capped at [maxCards].
abstract final class InsightsService {
  static const int maxCards = 5;

  /// INS-001: share of life used above which a card shows.
  static const double lifespanUsed = 0.8;

  /// INS-001 cards per run (the worst first).
  static const int lifespanCards = 2;

  /// INS-002: days ahead.
  static const int documentDays = 60;

  /// INS-004: emergency pillar below this.
  static const int emergencyBelow = 50;

  /// INS-005: days without a check-off.
  static const int pausedDays = 30;

  /// INS-006: days ahead, and cards per run.
  static const int warrantyDays = 90;
  static const int warrantyCards = 2;

  /// INS-007: tasks in a week.
  static const int celebrateAt = 3;

  static List<HomeInsight> build(InsightInputs i) {
    final out = <HomeInsight>[];

    final worn = [
      for (final x in i.lifespan)
        if (x.used > lifespanUsed) x,
    ]..sort((a, b) => b.used.compareTo(a.used));
    for (final x in worn.take(lifespanCards)) {
      final past = x.used >= 1;
      out.add(
        HomeInsight(
          id: 'lifespan-${x.id}',
          kind: HomeInsightKind.lifespan,
          eyebrow: past ? 'PAST EXPECTED LIFE' : 'DUE SOON',
          title: past
              ? '${x.name} past its expected life'
              : '${x.name} nearing end of life',
          detail: '${x.ageYears} of ${x.lifeYears} years · start pricing',
          refId: x.id,
        ),
      );
    }

    if (i.expiringDocuments > 0) {
      final n = i.expiringDocuments;
      out.add(
        HomeInsight(
          id: 'documents',
          kind: HomeInsightKind.documents,
          eyebrow: 'EXPIRING SOON',
          title: n == 1
              ? '1 document expiring soon'
              : '$n documents expiring soon',
          detail: 'Renew before they lapse',
        ),
      );
    }

    final season = i.seasonName;
    if (season != null && i.seasonTotal > 0 && i.seasonDone < i.seasonTotal) {
      out.add(
        HomeInsight(
          id: 'seasonal',
          kind: HomeInsightKind.seasonal,
          eyebrow: 'SEASONAL · ${i.seasonDone} OF ${i.seasonTotal}',
          title: '${HomeSeason.title(season)} prep checklist',
          detail: HomeSeason.prepDetail(season),
        ),
      );
    }

    if (i.emergScore < emergencyBelow) {
      final missing =
          SetupStepsService.shutoffTotal - i.shutoffsComplete.length;
      out.add(
        HomeInsight(
          id: 'emergency',
          kind: HomeInsightKind.emergency,
          eyebrow: 'EMERGENCY INFO',
          title: missing > 0
              ? '$missing of ${SetupStepsService.shutoffTotal} '
                    'shutoffs missing'
              : 'Emergency info incomplete',
          detail: 'Know where they are before you need them',
        ),
      );
    }

    final since = i.daysSinceLastCompletion;
    final paused =
        i.hasTasks &&
        i.propertyAgeDays >= pausedDays &&
        (since == null || since >= pausedDays);
    if (paused) {
      out.add(
        const HomeInsight(
          id: 'paused',
          kind: HomeInsightKind.paused,
          eyebrow: 'PAUSED',
          title: 'Home maintenance paused',
          detail: 'Nothing checked off in 30 days',
        ),
      );
    }

    final warranties = [
      for (final w in i.warranties)
        if (w.daysLeft >= 0 && w.daysLeft <= warrantyDays) w,
    ]..sort((a, b) => a.daysLeft.compareTo(b.daysLeft));
    for (final w in warranties.take(warrantyCards)) {
      out.add(
        HomeInsight(
          id: 'warranty-${w.id}',
          kind: HomeInsightKind.warranty,
          eyebrow: 'IN ${w.daysLeft} DAYS',
          title: '${w.name} warranty ending',
          detail: 'Book a checkup while covered',
          refId: w.id,
        ),
      );
    }

    if (i.doneThisWeek >= celebrateAt) {
      out.add(
        HomeInsight(
          id: 'celebration',
          kind: HomeInsightKind.celebration,
          eyebrow: 'THIS WEEK',
          title: 'Great week — ${i.doneThisWeek} tasks done!',
          detail: 'Keep it going',
        ),
      );
    }

    return out.take(maxCards).toList();
  }
}
