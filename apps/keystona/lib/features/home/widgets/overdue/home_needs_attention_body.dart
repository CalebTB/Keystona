import 'package:flutter/widgets.dart';

import '../../models/home_snapshot.dart';
import 'overdue_block.dart';

/// Kit 2.26: score 40 to 70 with overdue work. Hero, "N OVERDUE" card, banner,
/// quick actions, This week panel.
class HomeNeedsAttentionBody extends StatelessWidget {
  const HomeNeedsAttentionBody({super.key, required this.snapshot});

  final HomeSnapshot snapshot;

  @override
  Widget build(BuildContext context) =>
      OverdueBlock(snapshot: snapshot, atRisk: false);
}
