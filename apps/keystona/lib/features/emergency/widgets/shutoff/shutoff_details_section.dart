import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../home_profile/widgets/shared/item_key_value.dart';
import '../../../home_profile/widgets/shared/item_key_value_card.dart';
import '../../../home_profile/widgets/shared/mono_section_label.dart';
import '../../presenters/shutoff_detail_rows.dart';
import '../../shutoff_copy.dart';

/// DETAILS: valve, turn, tools and when it was last tested, as a key/value
/// card.
class ShutoffDetailsSection extends StatelessWidget {
  const ShutoffDetailsSection({super.key, required this.rows});

  final List<DetailRow> rows;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const MonoSectionLabel(ShutoffCopy.details),
        SizedBox(height: a.of(AuroraSpacing.space3)),
        ItemKeyValueCard(
          rows: [
            for (final row in rows)
              ItemKeyValue(label: row.label, value: row.value),
          ],
        ),
      ],
    );
  }
}
