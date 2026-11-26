import '../../../core/motion/routes/card_origin.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/aurora_motion.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/widgets/aurora/aurora_reveal.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_view.dart';
import '../../maintenance/widgets/reminders/reminders_centered_page.dart';
import '../../maintenance/widgets/reminders/reminders_page.dart';
import '../models/item_ref.dart';
import '../models/scan_prefill.dart';
import '../models/system.dart';
import '../models/system_template.dart';
import '../models/systems_list_view.dart';
import '../providers/item_task_counts_provider.dart';
import '../providers/systems_provider.dart';
import '../systems_copy.dart';
import '../widgets/scan/scan_entry.dart';
import '../widgets/shared/item_filter_bar.dart';
import '../widgets/systems/systems_header.dart';
import '../widgets/systems/systems_list_card.dart';
import '../widgets/systems/systems_scan_button.dart';
import '../widgets/systems/systems_skeleton.dart';
import '../widgets/systems/systems_top_bar.dart';
import '../widgets/systems/system_suggestions.dart';
import '../../../core/theme/aurora_home_b.dart';

/// Systems list (kit: HomeSystems). Route: `/home/systems`.
///
/// Filter chips group the database categories (Heating & cooling, Water,
/// Structure, Electrical); sort is "Oldest first" or A to Z.
class SystemsScreen extends ConsumerStatefulWidget {
  const SystemsScreen({super.key});

  @override
  ConsumerState<SystemsScreen> createState() => _SystemsScreenState();
}

class _SystemsScreenState extends ConsumerState<SystemsScreen> {
  SystemGroup? _group;
  SystemSort _sort = SystemSort.oldestFirst;

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.homeProfile);
    }
  }

  void _add() => ScanEntry.open(context, ref, kind: ScanKind.system);

  void _open(String id) => context.push(
    AppRoutes.homeSystemDetail.replaceFirst(':systemId', id),
    extra: CardOrigin.fromLastTap(context),
  );

  void _addByHand() => context.push(AppRoutes.homeSystemsAdd);

  Future<void> _refresh() async {
    await ref.read(systemsProvider.notifier).refresh();
  }

  @override
  Widget build(BuildContext context) => CardOriginProbe(child: _body(context));

  Widget _body(BuildContext context) {
    final systems = ref.watch(systemsProvider);
    if (systems.hasError) {
      return RemindersCenteredPage(
        backLabel: SystemsCopy.homeBack,
        onBack: _back,
        child: ErrorView(
          message: SystemsCopy.loadError,
          onRetry: () => ref.invalidate(systemsProvider),
        ),
      );
    }
    final list = systems.value;
    if (list != null && list.isEmpty) return _empty();
    return _content(list);
  }

  Widget _empty() => RemindersCenteredPage(
    backLabel: SystemsCopy.homeBack,
    onBack: _back,
    child: Center(
      child: SingleChildScrollView(
        child: EmptyState(
          icon: Icons.home_repair_service_outlined,
          title: SystemsCopy.emptyTitle,
          subtitle: SystemsCopy.emptySubtitle,
          actionLabel: SystemsCopy.emptyAction,
          onAction: _addByHand,
          secondaryLabel: SystemsCopy.emptyScan,
          onSecondary: _add,
        ),
      ),
    ),
  );

  Widget _content(List<HomeSystem>? list) {
    final a = context.aurora;
    return RemindersPage(
      onRefresh: _refresh,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SystemsTopBar(onBack: _back, onAdd: _add),
          SizedBox(height: a.of(AuroraSpacing.space3)),
          AuroraSkeletonSwitcher(
            loading: list == null,
            skeleton: const SystemsSkeleton(),
            child: list == null ? const SizedBox.shrink() : _loaded(list),
          ),
        ],
      ),
    );
  }

  Widget _loaded(List<HomeSystem> list) {
    final a = context.aurora;
    final counts = ref.watch(itemTaskCountsProvider);
    final brief = ref.watch(propertyBriefProvider).value;
    final present = SystemsListView.groupsPresent(list);
    // A filter whose last system was removed falls back to "All".
    final group = present.contains(_group) ? _group : null;
    final items = SystemsListView.items(
      list,
      group: group,
      sort: _sort,
      yearBuilt: brief?.yearBuilt,
    );
    final all = SystemsListView.items(
      list,
      sort: _sort,
      yearBuilt: brief?.yearBuilt,
    );
    final shownIds = {for (final i in items) i.system.id};
    final suggestions = SystemTemplates.suggestionsFor(
      yearBuilt: brief?.yearBuilt,
      tracked: list,
      limit: AuroraHomeBSizes.maxSuggestions,
    );
    final online = ScanEntry.isOnline(ref);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AuroraRevealItem(
          index: 0,
          child: SystemsHeader(
            eyebrow: SystemsCopy.listEyebrow(
              address: brief?.addressLine1,
              tracked: list.length,
              aging: SystemsListView.agingCount(
                list,
                yearBuilt: brief?.yearBuilt,
              ),
            ),
          ),
        ),
        SizedBox(height: a.of(AuroraSpacing.space7)),
        AuroraRevealItem(
          index: 1,
          child: ItemFilterBar<SystemGroup?>(
            horizontalInset: 0,
            options: [
              ItemFilterOption(
                value: null,
                label: SystemsCopy.filterAll(list.length),
              ),
              for (final g in present)
                ItemFilterOption(value: g, label: g.label),
            ],
            selected: group,
            onSelected: (g) => setState(() => _group = g),
            shownCount: items.length,
            sortLabels: const [SystemsCopy.sortOldest, SystemsCopy.sortAz],
            sortIndex: _sort.index,
            onSortChanged: (i) => setState(() => _sort = SystemSort.values[i]),
          ),
        ),
        SizedBox(height: a.of(AuroraSpacing.space5)),
        AuroraRevealItem(
          index: 2,
          child: SystemsListCard(
            items: all,
            shownIds: shownIds,
            taskCount: (id) => counts[ItemRef.system(id)] ?? 0,
            onOpen: _open,
          ),
        ),
        if (suggestions.isNotEmpty) ...[
          SizedBox(height: a.of(AuroraSpacing.space9)),
          AuroraRevealItem(
            index: 3,
            child: SystemSuggestions(
              yearBuilt: brief?.yearBuilt,
              templates: suggestions,
              onPick: (t) => context.push(AppRoutes.homeSystemsAdd, extra: t),
            ),
          ),
        ],
        SizedBox(height: a.of(AuroraSpacing.space8)),
        AuroraRevealItem(
          index: 4,
          child: Opacity(
            opacity: online ? 1 : AuroraOpacity.disabled,
            child: SystemsScanButton(onTap: _add),
          ),
        ),
      ],
    );
  }
}
