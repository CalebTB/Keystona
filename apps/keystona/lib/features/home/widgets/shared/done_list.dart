import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_home_tab_a.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../home_copy.dart';
import '../../models/home_task.dart';
import '../../services/home_format.dart';

/// Plain rows of finished tasks: olive check, name, date.
class DoneList extends StatelessWidget {
  const DoneList({super.key, required this.items, required this.onItem});

  final List<HomeDoneTask> items;
  final ValueChanged<HomeDoneTask> onItem;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return Text(HomeCopy.doneEmpty, style: AuroraHomeTabType.note);
    }
    final a = context.aurora;
    return Column(
      children: [
        for (final d in items)
          AuroraPressable(
            onTap: () => onItem(d),
            semanticLabel: '${d.name}, ${HomeFormat.doneDate(d.completedDate)}',
            child: Container(
              constraints: BoxConstraints(
                minHeight: a.minControl(AuroraSizes.minTouch),
              ),
              child: ExcludeSemantics(
                child: Row(
                  children: [
                    Icon(
                      Icons.check_rounded,
                      size: a.of(AuroraHomeTabSizes.doneGlyph),
                      color: AuroraColors.olive,
                    ),
                    SizedBox(width: a.of(AuroraSpacing.space4)),
                    Expanded(
                      child: Text(
                        d.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AuroraHomeTabType.rowTitle,
                      ),
                    ),
                    SizedBox(width: a.of(AuroraSpacing.space4)),
                    Text(
                      HomeFormat.doneDate(d.completedDate),
                      style: AuroraHomeTabType.rowDate,
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
