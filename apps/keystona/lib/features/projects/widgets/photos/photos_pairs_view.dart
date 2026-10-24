import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../services/photo_grouping_service.dart';
import 'pair_card.dart';
import 'pair_make_button.dart';

/// The Pairs view: a card per pair, then "Make a pair".
class PhotosPairsView extends StatelessWidget {
  const PhotosPairsView({
    super.key,
    required this.rows,
    required this.onOpen,
    required this.onMake,
  });

  final List<PairRow> rows;
  final ValueChanged<PairRow> onOpen;
  final VoidCallback onMake;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final row in rows) ...[
          PairCard(
            key: ValueKey(row.pair.id),
            row: row,
            onTap: () => onOpen(row),
          ),
          SizedBox(height: a.of(AuroraSpacing.space8)),
        ],
        PairMakeButton(onTap: onMake),
      ],
    );
  }
}
