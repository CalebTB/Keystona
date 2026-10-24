import 'package:flutter/material.dart';

import '../../../core/theme/aurora_projects_people_docs.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';
import 'projdoc_group_card.dart';

/// A label and its value in one row of a [ContractorKeyValueCard].
class ContractorKeyValue {
  const ContractorKeyValue(this.label, this.value);

  final String label;
  final String value;
}

/// Label at the left (natural width), value filling the rest and aligned to
/// the right edge: "DAYS · Mon – Thu".
class ContractorKeyValueCard extends StatelessWidget {
  const ContractorKeyValueCard({super.key, required this.rows});

  final List<ContractorKeyValue> rows;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return ProjdocGroupCard(
      children: [
        for (final row in rows)
          ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: a.minControl(AuroraPeopleSizes.keyRowMin),
            ),
            child: Padding(
              padding: a.symmetric(
                horizontal: AuroraSpacing.space7,
                vertical: AuroraSpacing.space4,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(row.label.toUpperCase(), style: AuroraType.label),
                  SizedBox(width: a.of(AuroraSpacing.space6)),
                  Expanded(
                    child: Text(
                      row.value,
                      textAlign: TextAlign.end,
                      style: AuroraPeopleType.keyValue,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
