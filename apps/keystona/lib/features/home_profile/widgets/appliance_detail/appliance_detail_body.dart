/// The Appliance detail page body (split from
/// `appliance_detail_screen.dart`).
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../maintenance/models/maintenance_task.dart';
import '../../../maintenance/providers/maintenance_tasks_provider.dart';
import '../../../maintenance/providers/tasks_today_provider.dart';
import '../../../maintenance/widgets/actions/task_menu.dart';
import '../../../maintenance/widgets/actions/task_quick_done.dart';
import '../../appliance_copy.dart';
import '../../lifespan/appliance_lifespan.dart';
import '../../models/appliance.dart';
import '../../models/appliance_care_tips.dart';
import '../../models/appliance_dates.dart';
import '../../models/item_photo_type.dart';
import '../../models/item_ref.dart';
import '../../models/item_tasks.dart';
import '../../models/appliance_warranty_check.dart';
import '../../providers/item_data_providers.dart';
import '../../providers/item_photos_provider.dart';
import '../../providers/item_service_log_provider.dart';
import '../../widgets/appliance_detail/appliance_detail_mapper.dart';
import '../../widgets/appliance_detail/appliance_health_chip.dart';
import '../../widgets/appliance_detail/appliance_specs_card.dart';
import '../../widgets/appliance_detail/appliance_warranty_callout.dart';
import '../../widgets/item_photos/item_photo_image.dart';
import '../../widgets/service/log_service_sheet.dart';
import '../../widgets/shared/dashed_action_button.dart';
import '../../widgets/shared/item_documents_card.dart';
import '../../widgets/shared/item_hero.dart';
import '../../widgets/shared/item_history_timeline.dart';
import '../../widgets/shared/item_key_value_card.dart';
import '../../widgets/shared/item_lifespan_card.dart';
import '../../widgets/shared/item_next_up_list.dart';
import '../../widgets/shared/mono_section_label.dart';
import '../../../../core/widgets/aurora/aurora_reveal.dart';

/// The loaded detail. Every section reads its own provider and falls back to
/// nothing, so a slow or failed one never hides the rest.
class ApplianceDetailBody extends ConsumerWidget {
  const ApplianceDetailBody({
    super.key,
    required this.appliance,
    required this.specsOpen,
    required this.checkBusy,
    required this.gap,
    required this.onPhotos,
    required this.onAllTasks,
    required this.onToggleSpecs,
    required this.onToggleCheck,
    required this.nextUpShown,
  });

  final Appliance appliance;
  final bool specsOpen;
  final bool checkBusy;
  final Widget gap;
  final VoidCallback onPhotos;
  final VoidCallback onAllTasks;
  final VoidCallback onToggleSpecs;
  final Future<void> Function(Appliance, DateTime, MaintenanceTask?, DateTime)
  onToggleCheck;
  final int nextUpShown;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = context.aurora;
    final item = ItemRef.appliance(appliance.id);
    final today = ref.watch(tasksTodayProvider);
    final tasks = ref.watch(maintenanceTasksProvider).value ?? const [];
    final photos = ref.watch(itemPhotosProvider(item)).value;
    final log = ref.watch(itemServiceLogProvider(item)).value ?? const [];
    final docs =
        ref
            .watch(
              itemDocumentsProvider(
                ItemDocumentsQuery(
                  item,
                  warrantyDocId: appliance.linkedWarrantyDocId,
                ),
              ),
            )
            .value ??
        const [];

    final reading = appliance.lifespanReading(now: today);
    final open = ItemTasks.open(tasks, item);
    final shownTasks = open.take(nextUpShown).toList();
    final ends = appliance.warrantyEndsOn;
    final check = ApplianceWarrantyCheck.existing(tasks, appliance.id);
    final bought = appliance.purchasedOn;
    final purchase = ApplianceDetailMapper.purchase(appliance);
    final identification = ApplianceDetailMapper.identification(appliance);
    final specs = ApplianceDetailMapper.specifications(appliance);
    final history = ApplianceDetailMapper.history(appliance, log);
    final docRows = ApplianceDetailMapper.documents(docs);
    final heroPhoto =
        photos?.photos
            .where(
              (p) => ItemPhotoType.fromValue(p.photoType) == ItemPhotoType.unit,
            )
            .firstOrNull ??
        photos?.photos.firstOrNull;
    final heroUrl = heroPhoto == null ? null : photos?.urlOf(heroPhoto);
    final location = appliance.location?.trim();
    final model = [
      [
        appliance.brand,
        appliance.modelNumber,
      ].whereType<String>().where((s) => s.trim().isNotEmpty).join(' '),
      if (location != null && location.isNotEmpty) location,
    ].where((s) => s.isNotEmpty).join(' · ');
    final yearsLeft = reading.yearsLeft;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AuroraRevealItem(
          index: 0,
          child: ItemHero(
            eyebrow: ApplianceCopy.eyebrow(appliance),
            title: appliance.name,
            statusChip: ApplianceHealthChip(
              status: appliance.status,
              reading: reading,
            ),
            subtitle: model.isEmpty ? null : model,
            photoTag: ApplianceCopy.unitTag,
            photoImage: heroUrl == null
                ? null
                : ItemPhotoImage(url: heroUrl, cacheKey: heroPhoto?.filePath),
            photoBadge: (photos?.count ?? 0) == 0
                ? ApplianceCopy.addPhotoBadge
                : ApplianceCopy.photoBadge(photos!.count),
            onPhotoBadgeTap: onPhotos,
            onPhotoTap: onPhotos,
          ),
        ),
        if (ends != null && ApplianceWarrantyCheck.endsSoon(ends, today)) ...[
          gap,
          AuroraRevealItem(
            index: 1,
            child: ApplianceWarrantyCallout(
              daysLeft: ApplianceWarrantyCheck.daysLeft(ends, today),
              endsOn: ends,
              checkDue: check?.dueDate,
              busy: checkBusy,
              onToggleCheck: () => onToggleCheck(appliance, ends, check, today),
            ),
          ),
        ],
        gap,
        AuroraRevealItem(
          index: 2,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const MonoSectionLabel(ApplianceCopy.lifespan),
              SizedBox(height: a.of(AuroraSpacing.space3)),
              ItemLifespanCard(
                reading: reading,
                startLabel: bought == null
                    ? null
                    : ApplianceCopy.bought(bought),
                body: yearsLeft == null
                    ? const TextSpan(text: ApplianceCopy.lifespanNeedsDate)
                    : TextSpan(
                        children: [
                          TextSpan(
                            text: ApplianceCopy.lifespanBody(reading),
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          TextSpan(
                            text:
                                ' ${ApplianceCareTips.forAppliance(appliance)}',
                          ),
                        ],
                      ),
              ),
            ],
          ),
        ),
        gap,
        AuroraRevealItem(
          index: 3,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              MonoSectionLabel(
                ApplianceCopy.nextUpTitle(
                  open.length < nextUpShown ? open.length : nextUpShown,
                ),
              ),
              SizedBox(height: a.of(AuroraSpacing.space3)),
              ItemNextUpList(
                tasks: [
                  for (final t in shownTasks)
                    ApplianceDetailMapper.nextUp(t, today),
                ],
                onTap: (id) => context.push(
                  AppRoutes.maintenanceTaskDetail.replaceFirst(':taskId', id),
                ),
                onToggle: (id) => TaskQuickDone.run(
                  context,
                  ref,
                  shownTasks.firstWhere((t) => t.id == id),
                ),
                onLongPress: (id) => TaskMenu.show(
                  context,
                  ref,
                  shownTasks.firstWhere((t) => t.id == id),
                ),
                allLabel: open.isNotEmpty
                    ? ApplianceCopy.allTasks(open.length)
                    : ApplianceCopy.addTask,
                onAll: open.isNotEmpty
                    ? onAllTasks
                    : () => context.push(
                        AppRoutes.maintenanceCreateFor(appliance.id),
                      ),
              ),
            ],
          ),
        ),
        if (purchase.isNotEmpty) ...[
          gap,
          AuroraRevealItem(
            index: 4,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const MonoSectionLabel(ApplianceCopy.purchaseTitle),
                SizedBox(height: a.of(AuroraSpacing.space3)),
                ItemKeyValueCard(rows: purchase),
              ],
            ),
          ),
        ],
        if (identification.isNotEmpty) ...[
          gap,
          AuroraRevealItem(
            index: 5,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const MonoSectionLabel(ApplianceCopy.identificationTitle),
                SizedBox(height: a.of(AuroraSpacing.space3)),
                ItemKeyValueCard(rows: identification),
              ],
            ),
          ),
        ],
        if (specs.isNotEmpty) ...[
          gap,
          AuroraRevealItem(
            index: 6,
            child: ApplianceSpecsCard(
              rows: specs,
              expanded: specsOpen,
              onToggle: onToggleSpecs,
            ),
          ),
        ],
        gap,
        AuroraRevealItem(
          index: 7,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              MonoSectionLabel(
                ApplianceCopy.historyTitle(history.length),
                trailing: ApplianceDetailMapper.historyTotal(appliance, log),
              ),
              SizedBox(height: a.of(AuroraSpacing.space3)),
              if (history.isNotEmpty) ...[
                ItemHistoryTimeline(
                  rows: history,
                  loaded: ref.watch(itemServiceLogProvider(item)).hasValue,
                  onEntryTap: (id) {
                    final entry = log.where((e) => e.id == id).firstOrNull;
                    if (entry == null) return;
                    LogServiceSheet.show(context, ref, item, editing: entry);
                  },
                ),
                SizedBox(height: a.of(AuroraSpacing.space4)),
              ],
              DashedActionButton(
                icon: Icons.add,
                label: ApplianceCopy.logService,
                onTap: () => LogServiceSheet.show(context, ref, item),
              ),
            ],
          ),
        ),
        if (docRows.isNotEmpty) ...[
          gap,
          AuroraRevealItem(
            index: 8,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                MonoSectionLabel(ApplianceCopy.documentsTitle(docRows.length)),
                SizedBox(height: a.of(AuroraSpacing.space3)),
                ItemDocumentsCard(
                  rows: docRows,
                  onTap: (id) => context.push(
                    AppRoutes.documentDetail.replaceFirst(':documentId', id),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
