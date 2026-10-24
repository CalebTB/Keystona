import 'package:flutter/material.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_projects_people_docs.dart';
import '../../../core/theme/aurora_radius.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_sizes.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';
import '../../../core/widgets/aurora/aurora_pressable.dart';
import '../contractors_copy.dart';

/// Call (filled), Text and Email (outline), side by side with the same
/// width. A channel the contact has no number or address for is left out.
class ContractorActionRow extends StatelessWidget {
  const ContractorActionRow({
    super.key,
    this.onCall,
    this.onText,
    this.onEmail,
  });

  final VoidCallback? onCall;
  final VoidCallback? onText;
  final VoidCallback? onEmail;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final buttons = <Widget>[
      if (onCall != null)
        _Action(
          label: ContractorsCopy.call,
          icon: Icons.phone_outlined,
          onTap: onCall!,
          filled: true,
        ),
      if (onText != null)
        _Action(
          label: ContractorsCopy.text,
          icon: Icons.chat_bubble_outline,
          onTap: onText!,
        ),
      if (onEmail != null)
        _Action(
          label: ContractorsCopy.email,
          icon: Icons.mail_outline,
          onTap: onEmail!,
        ),
    ];
    if (buttons.isEmpty) return const SizedBox.shrink();
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < buttons.length; i++) ...[
            if (i > 0) SizedBox(width: a.of(AuroraSpacing.space3)),
            Expanded(child: buttons[i]),
          ],
        ],
      ),
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({
    required this.label,
    required this.icon,
    required this.onTap,
    this.filled = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final fg = filled ? AuroraColors.paper : AuroraColors.ink;
    return AuroraPressable(
      onTap: onTap,
      semanticLabel: label,
      child: Container(
        constraints: BoxConstraints(
          minHeight: a.minControl(AuroraPeopleSizes.actionHeight),
        ),
        padding: a.symmetric(horizontal: AuroraSpacing.space2),
        decoration: BoxDecoration(
          color: filled ? AuroraColors.cobalt : AuroraColors.paper,
          borderRadius: AuroraRadius.xl,
          border: filled
              ? null
              : Border.all(
                  color: AuroraColors.inkBorderStrong,
                  width: AuroraBorders.regular,
                ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: a.of(AuroraIconSizes.md), color: fg),
            SizedBox(height: a.of(AuroraSpacing.space1)),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AuroraType.buttonSm.copyWith(color: fg),
            ),
          ],
        ),
      ),
    );
  }
}
