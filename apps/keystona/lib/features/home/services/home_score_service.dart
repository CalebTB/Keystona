import '../models/home_snapshot.dart';

/// Direction of the score trend.
enum ScoreTrend { up, down, flat, none }

/// What the hero draws for a [HomeScore].
class ScoreDisplay {
  const ScoreDisplay({
    required this.number,
    required this.caption,
    required this.trend,
    required this.trendLabel,
    required this.pillars,
    required this.semanticLabel,
  });

  /// The big number, or null for the dash (first 30 days).
  final int? number;

  /// "FIRST 30 DAYS" / "DAY 19 OF 30" under the dash; null once scored.
  final String? caption;
  final ScoreTrend trend;

  /// "↗ +4" / "↘ −9"; null when there is no trend.
  final String? trendLabel;

  /// "MAINT 78 · DOCS 91 · EMERG 80".
  final String pillars;
  final String semanticLabel;
}

/// Display rules for the three-pillar score. The numbers come from
/// `get_home_score_breakdown`; this only decides what is shown.
abstract final class HomeScoreService {
  /// Weights of the composite (Health Score Algorithm).
  static const double weightMaint = 0.5;
  static const double weightDocs = 0.3;
  static const double weightEmerg = 0.2;

  /// Days of data before a score shows.
  static const int withholdDays = 30;

  /// Up to this day the dash says "FIRST 30 DAYS"; after it "DAY n OF 30".
  static const int firstDaysUntil = 7;

  static const String up = '↗';
  static const String down = '↘';
  static const String flat = '→';
  static const String minus = '−';

  /// Mirror of the server composite, for tests and previews.
  static int composite(int maint, int docs, int emerg) =>
      (maint * weightMaint + docs * weightDocs + emerg * weightEmerg).round();

  /// True when the home is younger than [withholdDays] days.
  static bool isWithheld(int propertyAgeDays) => propertyAgeDays < withholdDays;

  static ScoreDisplay display(HomeScore s) {
    final withheld = s.withheld || isWithheld(s.propertyAgeDays);
    final pillars = 'MAINT ${s.maint} · DOCS ${s.docs} · EMERG ${s.emerg}';
    final delta = s.trendDelta;
    final hasTrend = !withheld && delta != null;
    final trend = !hasTrend
        ? ScoreTrend.none
        : delta > 0
        ? ScoreTrend.up
        : delta < 0
        ? ScoreTrend.down
        : ScoreTrend.flat;
    final trendLabel = switch (trend) {
      ScoreTrend.up => '$up +$delta',
      ScoreTrend.down => '$down $minus${delta!.abs()}',
      ScoreTrend.flat => '$flat 0',
      ScoreTrend.none => null,
    };
    final day = s.propertyAgeDays.clamp(1, withholdDays);
    final caption = !withheld
        ? null
        : day <= firstDaysUntil
        ? 'FIRST 30 DAYS'
        : 'DAY $day OF $withholdDays';
    final semantic = withheld
        ? 'Home health score not ready yet. ${caption ?? ''}'
        : 'Home health ${s.composite}'
              '${switch (trend) {
                ScoreTrend.up => ', up $delta since last month',
                ScoreTrend.down => ', down ${delta!.abs()} since last month',
                _ => '',
              }}';
    return ScoreDisplay(
      number: withheld ? null : s.composite,
      caption: caption,
      trend: trend,
      trendLabel: trendLabel,
      pillars: pillars,
      semanticLabel: semantic,
    );
  }

  /// Ring fill (0..1) for each pillar, outer to inner: maint, docs, emerg.
  static List<double> ringFractions(HomeScore s) => [
    (s.maint / 100).clamp(0.0, 1.0),
    (s.docs / 100).clamp(0.0, 1.0),
    (s.emerg / 100).clamp(0.0, 1.0),
  ];
}
