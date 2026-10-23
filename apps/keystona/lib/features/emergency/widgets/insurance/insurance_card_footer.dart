import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_emergency_insurance.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../insurance_copy.dart';

/// "Claims line" and "Policy PDF" under the card body. Each shows only when it
/// has a target; a single button takes the full width. Stacks at large text.
class InsuranceCardFooter extends StatelessWidget {
  const InsuranceCardFooter({super.key, this.onClaims, this.onPdf});

  final VoidCallback? onClaims;
  final VoidCallback? onPdf;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final buttons = [
      if (onClaims != null)
        _FooterButton(
          icon: Icons.phone_outlined,
          label: InsuranceCopy.claimsLine,
          color: AuroraColors.cobalt,
          onTap: onClaims!,
        ),
      if (onPdf != null)
        _FooterButton(
          icon: Icons.description_outlined,
          label: InsuranceCopy.policyPdf,
          color: AuroraColors.ink,
          onTap: onPdf!,
        ),
    ];
    if (buttons.isEmpty) return const SizedBox.shrink();
    final stacked = a.textScale >= AuroraInsurance.stackTextScale;
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(
            color: AuroraColors.inkBorder,
            width: AuroraBorders.hairline,
          ),
        ),
      ),
      child: stacked
          ? Column(children: buttons)
          : IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < buttons.length; i++) ...[
                    if (i > 0)
                      const VerticalDivider(
                        width: AuroraBorders.hairline,
                        thickness: AuroraBorders.hairline,
                        color: AuroraColors.inkBorder,
                      ),
                    Expanded(child: buttons[i]),
                  ],
                ],
              ),
            ),
    );
  }
}

class _FooterButton extends StatelessWidget {
  const _FooterButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return AuroraPressable(
      onTap: onTap,
      semanticLabel: label,
      child: Container(
        constraints: BoxConstraints(
          minHeight: a.minControl(AuroraInsurance.footerMinHeight),
        ),
        padding: a.symmetric(horizontal: AuroraSpacing.space3),
        alignment: Alignment.center,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: a.of(AuroraIconSizes.sm), color: color),
            SizedBox(width: a.of(AuroraSpacing.space2)),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AuroraType.buttonSm.copyWith(color: color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
