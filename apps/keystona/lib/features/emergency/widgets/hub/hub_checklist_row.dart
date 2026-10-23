import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_emergency_hub.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../emergency_icons.dart';
import 'hub_icon_tile.dart';

/// One line of the Empty screen's checklist: icon tile, title, mono caption
/// and a circle at the end (cobalt for the next item, a check once done).
class HubChecklistRow extends StatelessWidget {
  const HubChecklistRow({
    super.key,
    required this.icon,
    required this.title,
    required this.caption,
    required this.onTap,
    this.done = false,
    this.next = false,
  });

  final IconData icon;
  final String title;
  final String caption;
  final VoidCallback onTap;
  final bool done;

  /// The item the screen asks for first.
  final bool next;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return AuroraPressable(
      onTap: onTap,
      semanticLabel: title,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: a.minControl(AuroraEmergencySizes.checklistRowMin),
        ),
        child: Padding(
          padding: a.symmetric(
            horizontal: AuroraSpacing.space6,
            vertical: AuroraSpacing.space5,
          ),
          child: Row(
            children: [
              HubIconTile(icon: icon),
              SizedBox(width: a.of(AuroraSpacing.space5)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AuroraType.h3),
                    SizedBox(height: a.of(AuroraSpacing.space1)),
                    Text(caption, style: AuroraType.meta),
                  ],
                ),
              ),
              SizedBox(width: a.of(AuroraSpacing.space3)),
              _Circle(done: done, next: next),
            ],
          ),
        ),
      ),
    );
  }
}

class _Circle extends StatelessWidget {
  const _Circle({required this.done, required this.next});

  final bool done;
  final bool next;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final color = done
        ? AuroraColors.olive
        : next
            ? AuroraColors.cobalt
            : AuroraColors.inkCheckBorder;
    return ExcludeSemantics(
      child: Container(
        width: a.of(AuroraSizes.checkCircle),
        height: a.of(AuroraSizes.checkCircle),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: color, width: AuroraBorders.emphasis),
        ),
        child: done
            ? Icon(
                EmergencyIcons.check,
                size: a.of(AuroraIconSizes.xs),
                color: color,
              )
            : null,
      ),
    );
  }
}
