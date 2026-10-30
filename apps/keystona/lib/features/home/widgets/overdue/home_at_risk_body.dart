import 'package:flutter/widgets.dart';

import '../../models/home_snapshot.dart';
import 'overdue_block.dart';

/// Kit 2.27: score under 40. Like needs attention, plus quick wins, a solid
/// coral "Review all" and up to two banners.
class HomeAtRiskBody extends StatelessWidget {
  const HomeAtRiskBody({super.key, required this.snapshot});

  final HomeSnapshot snapshot;

  @override
  Widget build(BuildContext context) =>
      OverdueBlock(snapshot: snapshot, atRisk: true);
}
