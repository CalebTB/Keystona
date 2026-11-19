import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../help_content.dart';
import '../../settings_copy.dart';
import 'help_faq_tile.dart';

/// Section title plus the bordered accordion of [faqs], or the no-match line.
class HelpFaqList extends StatelessWidget {
  const HelpFaqList({
    super.key,
    required this.title,
    required this.faqs,
    required this.isOpen,
    required this.onToggle,
  });

  final String title;
  final List<HelpFaq> faqs;
  final bool Function(HelpFaq faq) isOpen;
  final ValueChanged<HelpFaq> onToggle;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(header: true, child: Text(title, style: AuroraType.label)),
        SizedBox(height: a.of(AuroraSpacing.space3)),
        if (faqs.isEmpty)
          Text(
            SettingsCopy.helpNoMatch,
            style: AuroraType.bodyLg.copyWith(color: AuroraColors.inkSubtle),
          )
        else
          DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              borderRadius: AuroraRadius.xl,
              border: Border.all(
                color: AuroraColors.inkBorder,
                width: AuroraBorders.regular,
              ),
            ),
            child: ClipRRect(
              borderRadius: AuroraRadius.xl,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < faqs.length; i++) ...[
                    if (i > 0)
                      const Divider(
                        height: AuroraBorders.hairline,
                        thickness: AuroraBorders.hairline,
                        color: AuroraColors.inkBorder,
                      ),
                    HelpFaqTile(
                      key: ValueKey(faqs[i].question),
                      question: faqs[i].question,
                      answer: faqs[i].answer,
                      open: isOpen(faqs[i]),
                      onToggle: () => onToggle(faqs[i]),
                    ),
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  }
}
