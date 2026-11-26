import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/widgets/aurora/aurora_resort_list.dart';
import '../../models/systems_list_view.dart';
import '../../models/system_reading.dart';
import '../../systems_copy.dart';
import '../shared/item_list_row.dart';
import '../shared/item_row_group.dart';
import 'system_icons.dart';

/// The list card: one `ItemListRow` per system.
class SystemsListCard extends StatelessWidget {
  const SystemsListCard({
    super.key,
    required this.items,
    required this.taskCount,
    required this.onOpen,
    this.shownIds,
  });

  /// Every system in display order; [shownIds] says which show (C9: the
  /// filter re-sorts the rows in place). Null shows all.
  final List<SystemListItem> items;
  final Set<String>? shownIds;

  /// Open tasks for a system id.
  final int Function(String id) taskCount;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    final shown = shownIds ?? {for (final i in items) i.system.id};
    final firstId = items
        .where((i) => shown.contains(i.system.id))
        .firstOrNull
        ?.system
        .id;
    return ItemRowGroup(
      children: [
        AuroraResortList<SystemListItem>(
          items: items,
          keyOf: (i) => i.system.id,
          isVisible: (i) => shown.contains(i.system.id),
          builder: (context, item) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (item.system.id != firstId)
                const Divider(
                  height: AuroraBorders.hairline,
                  thickness: AuroraBorders.hairline,
                  color: AuroraColors.inkBorder,
                ),
              ItemListRow(
                icon: SystemIcons.forCategory(item.system.category),
                name: item.system.name,
                subtitle: item.system.subtitle,
                reading: item.reading,
                warrantyNote: item.warrantyEndsOn == null
                    ? null
                    : SystemsCopy.warrantyNote(item.warrantyEndsOn!),
                taskCount: taskCount(item.system.id),
                onTap: () => onOpen(item.system.id),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
