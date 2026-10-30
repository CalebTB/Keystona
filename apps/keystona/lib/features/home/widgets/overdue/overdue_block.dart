import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../home_nav.dart';
import '../../models/home_snapshot.dart';
import '../../services/quick_wins_service.dart';
import 'chevron_pill.dart';
import 'home_state_frame.dart';
import 'overdue_actions.dart';
import 'overdue_card.dart';
import 'quick_wins_card.dart';

/// Needs attention and at risk share one body: the frame around an
/// [OverdueCard]. [atRisk] adds the quick wins card and makes "Review all"
/// the one solid coral button.
class OverdueBlock extends ConsumerWidget {
  const OverdueBlock({super.key, required this.snapshot, required this.atRisk});

  final HomeSnapshot snapshot;
  final bool atRisk;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final actions = OverdueActions(context, ref);
    final wins = atRisk
        ? QuickWinsService.build(snapshot.overdue, snapshot.score)
        : null;
    return HomeStateFrame(
      snapshot: snapshot,
      block: OverdueCard(
        tasks: snapshot.overdue,
        today: snapshot.now,
        onMarkDone: actions.markDone,
        onSnooze: actions.snooze,
        onOpen: (t) => HomeNav.task(context, t.id),
        onMenu: actions.menu,
        onReviewAll: () => HomeNav.tasksTab(context),
        reviewTone: atRisk ? ChevronPillTone.coral : ChevronPillTone.outline,
        extra: wins == null ? null : QuickWinsCard(sentence: wins.sentence),
      ),
    );
  }
}
