import 'package:flutter/cupertino.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_motion.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_settings_b.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';

/// One accordion row: the question with a chevron, and the answer when open.
class HelpFaqTile extends StatelessWidget {
  const HelpFaqTile({
    super.key,
    required this.question,
    required this.answer,
    required this.open,
    required this.onToggle,
  });

  final String question;
  final String answer;
  final bool open;
  final VoidCallback onToggle;

  /// Half a turn: the chevron points up while open.
  static const double _openTurns = 0.5;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final pad = a.of(AuroraSpacing.space6);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AuroraPressable(
          onTap: onToggle,
          selected: open,
          semanticLabel: question,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: a.minControl(AuroraSettingsBSizes.faqMinHeight),
            ),
            child: Padding(
              padding: EdgeInsets.all(pad),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      question,
                      style: AuroraSettingsBType.rowTitle,
                    ),
                  ),
                  SizedBox(width: a.of(AuroraSpacing.space4)),
                  AnimatedRotation(
                    turns: open ? _openTurns : 0,
                    duration: AuroraMotion.of(context).jump(AuroraMotion.standard),
                    curve: AuroraMotion.out,
                    child: Icon(
                      CupertinoIcons.chevron_down,
                      size: a.of(AuroraSettingsBSizes.chevron),
                      color: AuroraColors.inkPlaceholder,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (open)
          Padding(
            padding: EdgeInsets.fromLTRB(pad, 0, pad, pad),
            child: Text(answer, style: AuroraSettingsBType.answer),
          ),
      ],
    );
  }
}
