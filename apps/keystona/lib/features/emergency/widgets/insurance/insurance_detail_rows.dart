import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_emergency_insurance.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';

/// Label left, value right, hairline between rows. The label keeps its natural
/// width and the value takes the rest and wraps.
class InsuranceDetailRows extends StatelessWidget {
  const InsuranceDetailRows({super.key, required this.rows});

  final List<({String label, String value})> rows;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      children: [
        for (var i = 0; i < rows.length; i++)
          DecoratedBox(
            decoration: BoxDecoration(
              border: i == 0
                  ? null
                  : const Border(
                      top: BorderSide(
                        color: AuroraColors.inkBorder,
                        width: AuroraBorders.hairline,
                      ),
                    ),
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                vertical: a.of(AuroraInsurance.rowPadV),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(rows[i].label, style: AuroraType.label),
                  SizedBox(width: a.of(AuroraSpacing.space4)),
                  Expanded(
                    child: Text(
                      rows[i].value,
                      textAlign: TextAlign.end,
                      style: AuroraInsuranceType.rowValue,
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
