import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_tasks_c.dart';
import '../../../../core/widgets/aurora/aurora_reveal.dart';
import '../../models/reminder_groups.dart';
import '../../models/reminder_item.dart';
import '../../reminders_copy.dart';
import 'house_group_section.dart';
import 'reminder_info_card.dart';
import 'reminder_stat_tiles.dart';
import 'reminders_header.dart';
import 'yours_section.dart';

/// Everything under the back link on Around the house.
class HomeRemindersBody extends StatelessWidget {
  const HomeRemindersBody({
    super.key,
    required this.data,
    required this.onToggle,
    required this.onPickFrequency,
    required this.onEdit,
    required this.onDelete,
    required this.onConfirmDelete,
    required this.onDeleteConfirmed,
    required this.onAdd,
  });

  final RemindersData data;
  final void Function(ReminderItem item, bool on) onToggle;
  final void Function(ReminderItem item) onPickFrequency;
  final void Function(ReminderItem item) onEdit;
  final void Function(ReminderItem item) onDelete;
  final Future<bool> Function(ReminderItem item) onConfirmDelete;
  final void Function(ReminderItem item) onDeleteConfirmed;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final section = SizedBox(height: a.of(AuroraTasksCSizes.blockGap));
    final house = [
      for (final i in data.items)
        if (i.isAroundTheHouse) i,
    ];
    final on = house.where((i) => i.enabled).length;
    final mine = ReminderGroups.mine(house);
    final groups = ReminderGroups.house(house);
    final eyebrow = RemindersCopy.homeEyebrow(data.addressLine?.toUpperCase());
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AuroraRevealItem(
          index: 0,
          child: RemindersHeader(
            eyebrow: eyebrow,
            title: RemindersCopy.homeTitle,
            blurb: RemindersCopy.homeBlurb,
          ),
        ),
        SizedBox(height: a.of(AuroraSpacing.space8)),
        AuroraRevealItem(
          index: 1,
          child: ReminderStatTiles(
            on: on,
            off: house.length - on,
            yours: mine.length,
          ),
        ),
        for (var i = 0; i < groups.length; i++) ...[
          section,
          AuroraRevealItem(
            index: 2 + i,
            child: HouseGroupSection(
              group: groups[i],
              climateZone: data.climateZone,
              onToggle: onToggle,
              onPickFrequency: onPickFrequency,
            ),
          ),
        ],
        section,
        AuroraRevealItem(
          index: 2 + groups.length,
          child: YoursSection(
            items: mine,
            onEdit: onEdit,
            onDelete: onDelete,
            onConfirmDelete: onConfirmDelete,
            onDeleteConfirmed: onDeleteConfirmed,
            onAdd: onAdd,
          ),
        ),
        section,
        const ReminderInfoCard(
          icon: Icons.done_all,
          text: RemindersCopy.homeHint,
          accent: true,
        ),
      ],
    );
  }
}
