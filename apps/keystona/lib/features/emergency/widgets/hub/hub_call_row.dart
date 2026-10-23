import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_emergency_hub.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import 'hub_call_button.dart';

/// A Hub row that opens something and has a call button at its end: a pinned
/// contact or an insurance policy. The title can carry a "24/7" tag.
class HubCallRow extends StatelessWidget {
  const HubCallRow({
    super.key,
    required this.leading,
    required this.title,
    required this.meta,
    required this.onOpen,
    this.callLabel,
    this.onCall,
    this.tag,
  });

  final Widget leading;
  final String title;
  final String meta;
  final VoidCallback onOpen;

  /// Null hides the call button (no number to call).
  final String? callLabel;
  final VoidCallback? onCall;

  /// "24/7".
  final String? tag;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final callable = onCall != null && callLabel != null;
    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: a.minControl(AuroraEmergencySizes.contactRowMin),
      ),
      child: Padding(
        padding: EdgeInsets.only(
          left: a.of(AuroraSpacing.space6),
          right: a.of(callable ? AuroraSpacing.space3 : AuroraSpacing.space6),
          top: a.of(AuroraSpacing.space4),
          bottom: a.of(AuroraSpacing.space4),
        ),
        child: Row(
          children: [
            Expanded(
              child: AuroraPressable(
                onTap: onOpen,
                semanticLabel: title,
                child: Row(
                  children: [
                    leading,
                    SizedBox(width: a.of(AuroraSpacing.space5)),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _TitleLine(title: title, tag: tag),
                          SizedBox(height: a.of(AuroraSpacing.space1)),
                          Text(meta, style: AuroraType.meta),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (callable) HubCallButton(label: callLabel!, onTap: onCall!),
          ],
        ),
      ),
    );
  }
}

class _TitleLine extends StatelessWidget {
  const _TitleLine({required this.title, required this.tag});

  final String title;
  final String? tag;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final style = AuroraType.rowTitle.copyWith(fontWeight: FontWeight.w600);
    if (tag == null) return Text(title, style: style);
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: a.of(AuroraSpacing.space2),
      children: [
        Text(title, style: style),
        DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: AuroraRadius.full,
            border: Border.all(
              color: AuroraColors.inkTileBorder,
              width: AuroraBorders.regular,
            ),
          ),
          child: Padding(
            padding: a.symmetric(
              horizontal: AuroraSpacing.space2,
              vertical: AuroraSpacing.space1,
            ),
            child: Text(tag!, style: AuroraEmergencyType.tiny),
          ),
        ),
      ],
    );
  }
}
