import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_home_tab_c.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../models/home_task.dart';
import '../../services/home_format.dart';

/// A compact overdue row: title, mono meta, "4 DAYS" in coral and a chevron.
/// Tap opens the task; long-press opens its menu (no ⋯ button).
class OverdueRow extends StatelessWidget {
  const OverdueRow({
    super.key,
    required this.task,
    required this.today,
    required this.onTap,
    required this.onLongPress,
  });

  final HomeTask task;
  final DateTime today;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final meta = HomeFormat.overdueMeta(task);
    final days = HomeFormat.overdueShort(task, today);
    return AuroraPressable(
      onTap: onTap,
      onLongPress: onLongPress,
      semanticLabel: '${task.name}. $meta. $days overdue',
      child: Container(
        constraints: BoxConstraints(
          minHeight: a.minControl(AuroraSizes.minTouch),
        ),
        padding: EdgeInsets.symmetric(
          vertical: a.of(AuroraHomeTabCSizes.rowPadV),
        ),
        decoration: const BoxDecoration(
          border: Border(
            top: BorderSide(
              color: AuroraColors.inkBorder,
              width: AuroraBorders.hairline,
            ),
          ),
        ),
        child: ExcludeSemantics(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AuroraHomeTabCType.rowTitle,
                    ),
                    if (meta.isNotEmpty) ...[
                      SizedBox(height: a.of(AuroraHomeTabCSizes.rowTextGap)),
                      Text(
                        meta,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AuroraType.meta,
                      ),
                    ],
                  ],
                ),
              ),
              SizedBox(width: a.of(AuroraSpacing.space4)),
              Text(days, style: AuroraHomeTabCType.trailingUrgent),
              Icon(
                Icons.chevron_right_rounded,
                size: a.of(AuroraHomeTabCSizes.rowChevron),
                color: AuroraColors.inkCheckBorder,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
