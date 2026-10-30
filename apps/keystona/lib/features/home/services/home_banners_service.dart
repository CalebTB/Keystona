import '../models/home_snapshot.dart';
import 'home_format.dart';
import 'setup_steps_service.dart';

/// Urgent banners and the "1 more" line (kit: insurance, emergency, freeze).
abstract final class HomeBannersService {
  /// Insurance becomes a banner this many days (or fewer) before it ends.
  static const int insuranceBannerDays = 3;

  /// Insurance shows as the "1 more" line up to this many days out.
  static const int insuranceMoreDays = 30;

  /// Emergency info banner shows below this emergency pillar score.
  static const int emergencyBelow = 50;

  /// Banners stacked at most (C5).
  static const int maxBanners = 2;

  static const String insuranceId = 'insurance';
  static const String emergencyId = 'emergency';
  static const String freezeId = 'freeze';

  /// Banners in stacking order, capped at [maxBanners].
  /// [insuranceEnds]/[carrier] come from `insurance_info`;
  /// [shutoffsComplete] from `utility_shutoffs`; [freeze] is the weather
  /// feed banner (not built yet, pass null).
  static List<HomeBanner> build({
    required DateTime today,
    DateTime? insuranceEnds,
    String? carrier,
    required List<String> shutoffsComplete,
    required int emergScore,
    HomeBanner? freeze,
  }) {
    final out = <HomeBanner>[];
    final days = insuranceEnds == null
        ? null
        : HomeFormat.daysBetween(today, insuranceEnds);
    if (days != null && days <= insuranceBannerDays) {
      out.add(_insurance(days, insuranceEnds!, carrier));
    }
    final missing = SetupStepsService.shutoffTotal - shutoffsComplete.length;
    if (missing > 0 && emergScore < emergencyBelow) {
      out.add(_emergency(shutoffsComplete));
    }
    if (freeze != null) out.add(freeze);
    return out.take(maxBanners).toList();
  }

  /// "Insurance renews in 9 days" when insurance ends soon but not soon
  /// enough for a banner; null otherwise.
  static String? moreLabel({required DateTime today, DateTime? insuranceEnds}) {
    if (insuranceEnds == null) return null;
    final days = HomeFormat.daysBetween(today, insuranceEnds);
    if (days <= insuranceBannerDays || days > insuranceMoreDays) return null;
    return 'Insurance renews in $days days';
  }

  static HomeBanner _insurance(int days, DateTime ends, String? carrier) {
    final expired = days < 0;
    final eyebrow = expired
        ? 'NO NEW POLICY SINCE ${HomeFormat.shortDate(ends)}'
        : days == 0
        ? 'RENEWS TODAY'
        : days == 1
        ? 'RENEWS TOMORROW'
        : 'RENEWS IN $days DAYS';
    return HomeBanner(
      id: insuranceId,
      kind: HomeBannerKind.insurance,
      tone: expired ? HomeBannerTone.urgent : HomeBannerTone.warning,
      eyebrow: eyebrow,
      title: carrier == null || carrier.isEmpty
          ? 'Home insurance'
          : 'Home insurance · $carrier',
      detail: expired
          ? 'Upload the renewal or call your agent'
          : 'Upload the new declarations page',
    );
  }

  static HomeBanner _emergency(List<String> complete) {
    const words = {'water': 'Water', 'gas': 'Gas', 'electrical': 'Electric'};
    final left = [
      for (final t in ['water', 'gas', 'electrical'])
        if (!complete.contains(t)) words[t]!,
    ];
    final detail = left.length == SetupStepsService.shutoffTotal
        ? "No shutoffs are set up"
        : left.length == 1
        ? '${left.first} isn’t set up'
        : "${left.sublist(0, left.length - 1).join(', ')} and "
              "${left.last.toLowerCase()} aren’t set up";
    return HomeBanner(
      id: emergencyId,
      kind: HomeBannerKind.emergency,
      tone: HomeBannerTone.warning,
      eyebrow: 'EMERGENCY INFO',
      title:
          '${left.length} of ${SetupStepsService.shutoffTotal} '
          'shutoffs missing',
      detail: detail,
    );
  }
}
