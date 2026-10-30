import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../home_nav.dart';
import '../../models/home_snapshot.dart';
import '../../providers/home_session_provider.dart';
import '../../services/away_service.dart';
import '../overdue/home_state_frame.dart';
import 'catch_up_button.dart';
import 'while_you_were_away.dart';

/// Kit 2.28: 30+ days away. Hero, "While you were away", the freeze banner,
/// "Catch up on N tasks", quick actions, This week panel. No overdue card.
/// Catch up marks the list seen, so it shows once per session.
class HomeReturningBody extends ConsumerWidget {
  const HomeReturningBody({super.key, required this.snapshot});

  final HomeSnapshot snapshot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = snapshot.away;
    final lastOpen = snapshot.lastAppOpen;
    final tasks = AwayService.taskCount(items);
    return HomeStateFrame(
      snapshot: snapshot,
      block: items.isEmpty || lastOpen == null
          ? null
          : WhileYouWereAway(
              items: items,
              range: AwayService.rangeLabel(lastOpen, snapshot.now),
              onItem: (i) => HomeNav.away(context, i),
            ),
      afterBanners: tasks == 0
          ? null
          : CatchUpButton(
              label: AwayService.catchUpLabel(items),
              onTap: () {
                ref.read(homeSessionProvider.notifier).markAwaySeen();
                HomeNav.tasksTab(context);
              },
            ),
    );
  }
}
