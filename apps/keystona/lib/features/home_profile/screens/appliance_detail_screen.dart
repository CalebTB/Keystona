import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/aurora_home_c.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/snackbar_service.dart';
import '../../maintenance/models/maintenance_task.dart';
import '../../maintenance/providers/maintenance_tasks_provider.dart';
import '../appliance_copy.dart';
import '../models/appliance.dart';
import '../models/item_ref.dart';
import '../models/scan_prefill.dart';
import '../models/appliance_warranty_check.dart';
import '../providers/appliance_detail_provider.dart';
import '../providers/item_photos_provider.dart';
import '../providers/item_service_log_provider.dart';
import '../providers/appliance_warranty_check_actions.dart';
import '../widgets/item/item_page.dart';
import '../widgets/item/item_skeleton.dart';
import '../widgets/item/item_top_bar.dart';
import '../widgets/item/item_top_bar_action.dart';
import '../../../core/widgets/aurora/aurora_reveal.dart';
import '../widgets/appliance_detail/appliance_detail_body.dart';

/// One appliance: hero, lifespan, next tasks, warranty, purchase,
/// identification, specifications, history and documents (kit:
/// ApplianceDetail). Route: `/home/appliances/:applianceId`.
class ApplianceDetailScreen extends ConsumerStatefulWidget {
  const ApplianceDetailScreen({super.key, required this.applianceId});

  final String applianceId;

  @override
  ConsumerState<ApplianceDetailScreen> createState() =>
      _ApplianceDetailScreenState();
}

class _ApplianceDetailScreenState extends ConsumerState<ApplianceDetailScreen> {
  /// Tasks drawn under "Next up"; the pill says how many there are in all.
  static const int _nextUpShown = 2;

  bool _specsOpen = true;
  bool _checkBusy = false;

  ItemRef get _item => ItemRef.appliance(widget.applianceId);

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.homeAppliances);
    }
  }

  void _edit(Appliance a) => context.push(
    AppRoutes.homeAppliancesAdd,
    extra: ItemFormArgs(existingAppliance: a),
  );

  void _photos() => context.push(
    AppRoutes.homeAppliancePhotos.replaceFirst(
      ':applianceId',
      widget.applianceId,
    ),
  );

  void _allTasks() => context.push(
    AppRoutes.homeApplianceTasks.replaceFirst(
      ':applianceId',
      widget.applianceId,
    ),
  );

  Future<void> _refresh() async {
    ref.invalidate(applianceDetailProvider(widget.applianceId));
    ref.invalidate(itemPhotosProvider(_item));
    ref.invalidate(itemServiceLogProvider(_item));
    await ref.read(maintenanceTasksProvider.notifier).refresh();
  }

  Future<void> _toggleCheck(
    Appliance a,
    DateTime ends,
    MaintenanceTask? existing,
    DateTime today,
  ) async {
    if (_checkBusy) return;
    setState(() => _checkBusy = true);
    try {
      if (existing != null) {
        await ApplianceWarrantyCheckActions.remove(ref, existing);
      } else {
        await ApplianceWarrantyCheckActions.add(
          ref,
          a,
          ApplianceWarrantyCheck.dueDate(ends, today),
        );
      }
    } catch (_) {
      if (mounted) SnackbarService.showError(context, ApplianceCopy.checkError);
    } finally {
      if (mounted) setState(() => _checkBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final detail = ref.watch(applianceDetailProvider(widget.applianceId));
    final back = ItemTopBar(backLabel: ApplianceCopy.detailBack, onBack: _back);
    final gap = SizedBox(height: context.aurora.of(AuroraSpacing.space8));

    if (detail.hasError) {
      return ItemPage(
        onRefresh: _refresh,
        fill: ErrorView(
          message: ApplianceCopy.detailLoadError,
          onRetry: () =>
              ref.invalidate(applianceDetailProvider(widget.applianceId)),
        ),
        child: back,
      );
    }
    if (detail.hasValue && detail.value == null) {
      return ItemPage(
        fill: const EmptyState(
          icon: Icons.search_off_outlined,
          title: ApplianceCopy.notFoundTitle,
          subtitle: ApplianceCopy.notFoundBody,
        ),
        child: back,
      );
    }
    final appliance = detail.value;
    return ItemPage(
      onRefresh: _refresh,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ItemTopBar(
            backLabel: ApplianceCopy.detailBack,
            onBack: _back,
            trailing: appliance == null
                ? null
                : ItemTopBarAction(
                    label: ApplianceCopy.edit,
                    onTap: () => _edit(appliance),
                  ),
          ),
          SizedBox(height: context.aurora.of(AuroraSpacing.space3)),
          AuroraSkeletonSwitcher(
            loading: appliance == null,
            skeleton: const ItemSkeleton(
              heights: [
                AuroraHomeCSizes.skeletonRow,
                AuroraHomeCSizes.skeletonHero,
                AuroraHomeCSizes.skeletonBlock,
              ],
            ),
            child: appliance == null
                ? const SizedBox.shrink()
                : ApplianceDetailBody(
                    appliance: appliance,
                    specsOpen: _specsOpen,
                    checkBusy: _checkBusy,
                    gap: gap,
                    onPhotos: _photos,
                    onAllTasks: _allTasks,
                    onToggleSpecs: () =>
                        setState(() => _specsOpen = !_specsOpen),
                    onToggleCheck: _toggleCheck,
                    nextUpShown: _nextUpShown,
                  ),
          ),
        ],
      ),
    );
  }
}
