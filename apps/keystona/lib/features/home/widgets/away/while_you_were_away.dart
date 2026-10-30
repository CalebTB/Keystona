import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_home_tab_c.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../home_problem_copy.dart';
import '../../models/home_snapshot.dart';
import 'away_row.dart';
import 'new_dot.dart';

/// "WHILE YOU WERE AWAY · OCT 4 → DEC 12" with the NEW key, then one
/// [AwayRow] per item.
class WhileYouWereAway extends StatelessWidget {
  const WhileYouWereAway({
    super.key,
    required this.items,
    required this.range,
    required this.onItem,
  });

  final List<AwayItem> items;

  /// "OCT 4 → DEC 12".
  final String range;
  final ValueChanged<AwayItem> onItem;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                HomeProblemCopy.awayHeader(range),
                style: AuroraHomeTabCType.awayHeader,
              ),
            ),
            SizedBox(width: a.of(AuroraHomeTabCSizes.newKeyGap)),
            const _NewKey(),
          ],
        ),
        SizedBox(height: a.of(AuroraHomeTabCSizes.labelBelow)),
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) SizedBox(height: a.of(AuroraHomeTabCSizes.awayRowGap)),
          AwayRow(
            key: ValueKey(items[i].id),
            item: items[i],
            onTap: () => onItem(items[i]),
          ),
        ],
      ],
    );
  }
}

class _NewKey extends StatelessWidget {
  const _NewKey();

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        NewDot(size: a.of(AuroraHomeTabCSizes.newKeyDot)),
        SizedBox(width: a.of(AuroraHomeTabCSizes.newKeyGap)),
        Text(HomeProblemCopy.newKey, style: AuroraHomeTabCType.newKey),
      ],
    );
  }
}
