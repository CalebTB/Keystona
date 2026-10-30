import '../models/home_snapshot.dart';
import 'home_format.dart';
import 'home_season.dart';
import 'home_state_service.dart';

/// The line under the greeting.
class HomeSubtitle {
  const HomeSubtitle(this.text, {this.urgent = false});

  /// Empty when there is nothing to say.
  final String text;

  /// Coral text (only the at-risk state).
  final bool urgent;

  bool get isEmpty => text.isEmpty;
}

/// Subtitle priority (D7, Dashboard Spec 4.1): state lines first, then
/// attention (overdue tasks plus visible banners), the active project, the
/// season, and last the generic line.
abstract final class HomeSubtitleService {
  /// Score above which "Your home is looking good" may show.
  static const int goodScoreAbove = 70;

  static HomeSubtitle build(
    HomeSnapshot s,
    HomeState state, {
    Set<String> hiddenBannerIds = const {},
  }) {
    final banners = s.banners.where((b) => !hiddenBannerIds.contains(b.id));
    switch (state) {
      case HomeState.emptyPlain:
        return HomeSubtitle(s.address ?? 'Let’s set up your home');
      case HomeState.midSetup:
        return const HomeSubtitle('Let’s set up your home');
      case HomeState.returning:
        final n = s.away.where((a) => a.kind == AwayKind.task).length;
        if (n > 0) {
          return HomeSubtitle(
            '${HomeFormat.tasks(n)} came due while you were away',
          );
        }
      case HomeState.atRisk:
        return HomeSubtitle(
          'Your home needs attention — ${s.overdue.length} tasks overdue',
          urgent: true,
        );
      default:
    }

    final overdue = s.overdue.length;
    final others = banners.length + (s.moreLabel == null ? 0 : 1);
    if (overdue >= 2) {
      return HomeSubtitle('$overdue tasks need attention');
    }
    if (overdue == 1) {
      if (others > 0) {
        return HomeSubtitle('${1 + others} things need attention');
      }
      final t = s.overdue.first;
      final n = HomeFormat.daysBetween(t.dueDate, s.now);
      return HomeSubtitle('${t.name} is $n ${n == 1 ? 'day' : 'days'} overdue');
    }
    if (others > 0) {
      return HomeSubtitle(
        others == 1
            ? '1 thing needs attention'
            : '$others things need attention',
      );
    }
    final project = s.activeProjectName;
    final percent = s.activeProjectPercent;
    if (project != null && percent != null) {
      return HomeSubtitle('$project is $percent% complete');
    }
    final season = s.seasonName;
    if (season != null && s.seasonTaskCount > 0) {
      return HomeSubtitle(
        '${HomeSeason.title(season)} prep season — '
        '${HomeFormat.tasks(s.seasonTaskCount)} on deck',
      );
    }
    if (!s.score.withheld && s.score.composite > goodScoreAbove) {
      return const HomeSubtitle('Your home is looking good');
    }
    return const HomeSubtitle('');
  }
}
