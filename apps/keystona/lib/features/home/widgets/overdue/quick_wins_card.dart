import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_home_tab_c.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../home_problem_copy.dart';

/// "Quick wins: the 3 shortest take 35 minutes together ..." in a lime-olive
/// outlined card with a bolt. [sentence] is `QuickWins.sentence`.
class QuickWinsCard extends StatelessWidget {
  const QuickWinsCard({super.key, required this.sentence});

  final String sentence;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Semantics(
      container: true,
      label: '${HomeProblemCopy.quickWinsLead} $sentence',
      child: ExcludeSemantics(
        child: Container(
          padding: a.all(AuroraSpacing.space5),
          decoration: BoxDecoration(
            borderRadius: AuroraRadius.lg,
            border: Border.all(
              color: AuroraColors.limeDeep,
              width: AuroraBorders.emphasis,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.bolt_rounded,
                size: a.of(AuroraHomeTabCSizes.winsIcon),
                color: AuroraColors.limeDeep,
              ),
              SizedBox(width: a.of(AuroraSpacing.space4)),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    text: HomeProblemCopy.quickWinsLead,
                    style: AuroraHomeTabCType.winsLead,
                    children: [
                      TextSpan(
                        text: ' $sentence',
                        style: AuroraHomeTabCType.winsBody,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
