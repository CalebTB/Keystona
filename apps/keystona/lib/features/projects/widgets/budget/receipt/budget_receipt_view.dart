import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../../core/theme/aurora_colors.dart';
import '../../../../../core/theme/aurora_motion.dart';
import '../../../../../core/theme/aurora_projects_budget.dart';
import '../../../../../core/theme/aurora_scale.dart';
import '../../../../../core/theme/aurora_spacing.dart';
import '../../../../../core/theme/aurora_typography.dart';
import '../../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../../../../core/widgets/aurora/aurora_resort_list.dart';
import '../../../../../core/widgets/aurora/aurora_row_transition.dart';
import '../../../budget_copy.dart';
import '../../../budget_format.dart';
import '../../../models/project_budget_item.dart';
import '../../../models/project_trip.dart';
import '../budget_dashed_box.dart';
import '../budget_segmented.dart';
import 'budget_dashed_rule.dart';
import 'budget_item_group_row.dart';
import 'budget_receipt_model.dart';
import 'budget_receipt_paper.dart';
import 'budget_receipt_totals.dart';
import 'budget_search_field.dart';
import 'budget_trip_section.dart';

/// The itemized receipt of a category: search, By trip / By item, and the
/// paper with its lines and totals. Used when the category has quantity lines
/// or more than twelve lines.
class BudgetReceiptView extends StatefulWidget {
  const BudgetReceiptView({
    super.key,
    required this.projectName,
    required this.categoryLabel,
    required this.items,
    required this.trips,
    required this.budget,
    required this.onEditLine,
    this.enterId,
  });

  final String projectName;
  final String categoryLabel;
  final List<ProjectBudgetItem> items;
  final List<ProjectTrip> trips;
  final double budget;
  final ValueChanged<ProjectBudgetItem> onEditLine;

  /// The line that was just added (or restored by Undo). It opens its trip,
  /// grows in at its place and flashes lime (B4); a new trip grows in too.
  final String? enterId;

  @override
  State<BudgetReceiptView> createState() => _BudgetReceiptViewState();
}

class _BudgetReceiptViewState extends State<BudgetReceiptView> {
  final TextEditingController _search = TextEditingController();
  Timer? _debounce;
  ReceiptMode _mode = ReceiptMode.byTrip;
  String _query = '';
  bool _showAllItems = false;
  final Set<String> _open = {};
  bool _openedFirst = false;
  late BudgetReceiptModel _model;

  /// The line and trip that animate in on the next build, then rest.
  String? _enterLine;
  String? _enterTrip;
  String? _consumedEnter;

  @override
  void initState() {
    super.initState();
    _model = _build();
    _openNewest();
    _takeEnter(const <String>{}, firstBuild: true);
  }

  @override
  void didUpdateWidget(BudgetReceiptView old) {
    super.didUpdateWidget(old);
    final tripsBefore = {for (final t in _model.trips) t.id};
    _model = _build();
    _openNewest();
    _takeEnter(tripsBefore);
  }

  /// Picks up [BudgetReceiptView.enterId] once: opens its trip and marks the
  /// line (and its trip, when that trip is new) to animate. They are cleared
  /// after the frame, so a trip folded and reopened later does not replay.
  void _takeEnter(Set<String> tripsBefore, {bool firstBuild = false}) {
    final id = widget.enterId;
    if (id == null || id == _consumedEnter) return;
    ReceiptTripView? trip;
    for (final t in _model.trips) {
      if (t.lines.any((l) => l.id == id)) trip = t;
    }
    if (trip == null) return;
    _open.add(trip.id);
    _enterLine = id;
    _enterTrip = !firstBuild && !tripsBefore.contains(trip.id) ? trip.id : null;
    _consumedEnter = id;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _enterLine = null;
      _enterTrip = null;
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  BudgetReceiptModel _build() => BudgetReceiptModel.from(
    items: widget.items,
    allTrips: widget.trips,
    budget: widget.budget,
    query: _query,
    showAllItems: _showAllItems,
    topItems: AuroraBudgetSizes.topItems,
  );

  /// The newest trip starts open; the rest are folded.
  void _openNewest() {
    if (_openedFirst || _model.trips.isEmpty) return;
    _open.add(_model.trips.first.id);
    _openedFirst = true;
  }

  void _onQuery(String value) {
    _debounce?.cancel();
    _debounce = Timer(AuroraMotion.searchDebounce, () {
      if (!mounted) return;
      setState(() {
        _query = value;
        _model = _build();
      });
    });
  }

  void _setMode(ReceiptMode mode) => setState(() => _mode = mode);

  bool get _allOpen =>
      _model.shownTrips.isNotEmpty &&
      _model.shownTrips.every((t) => _open.contains(t.id));

  void _flipAll() {
    setState(() {
      if (_mode == ReceiptMode.byTrip) {
        if (_allOpen) {
          _open.clear();
        } else {
          _open.addAll(_model.shownTrips.map((t) => t.id));
        }
      } else {
        _showAllItems = !_showAllItems;
        _model = _build();
      }
    });
  }

  String? get _flipLabel {
    if (_mode == ReceiptMode.byTrip) {
      return _allOpen ? BudgetCopy.foldAll : BudgetCopy.openAll;
    }
    if (_showAllItems) return BudgetCopy.topEight;
    return _model.hiddenItems.isEmpty ? null : BudgetCopy.showAll;
  }

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final gap = SizedBox(height: a.of(AuroraSpacing.space7));
    final flip = _flipLabel;
    final head = _model.tripCount == 0
        ? BudgetCopy.receiptHeadNoTrips(
            widget.items.length,
            BudgetFormat.money2(_model.spent),
            BudgetFormat.money(widget.budget),
          )
        : BudgetCopy.receiptHead(
            widget.items.length,
            _model.tripCount,
            BudgetFormat.money2(_model.spent),
            BudgetFormat.money(widget.budget),
          );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(head, style: AuroraType.meta),
        SizedBox(height: a.of(AuroraSpacing.space6)),
        BudgetSearchField(
          controller: _search,
          hint: BudgetCopy.searchHint(widget.items.length),
          onChanged: _onQuery,
        ),
        SizedBox(height: a.of(AuroraSpacing.space5)),
        Row(
          children: [
            Expanded(
              child: BudgetSegmented<ReceiptMode>(
                options: const [
                  (value: ReceiptMode.byTrip, label: BudgetCopy.byTrip),
                  (value: ReceiptMode.byItem, label: BudgetCopy.byItem),
                ],
                selected: _mode,
                onChanged: _setMode,
              ),
            ),
            if (flip != null) ...[
              SizedBox(width: a.of(AuroraSpacing.space5)),
              AuroraPressable(
                onTap: _flipAll,
                semanticLabel: flip,
                enforceTouchTarget: true,
                child: Text(
                  flip,
                  style: AuroraType.buttonSm.copyWith(
                    color: AuroraColors.cobalt,
                  ),
                ),
              ),
            ],
          ],
        ),
        gap,
        BudgetReceiptPaper(child: _paper(context)),
      ],
    );
  }

  Widget _paper(BuildContext context) {
    final a = context.aurora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          BudgetCopy.itemized(widget.categoryLabel),
          textAlign: TextAlign.center,
          style: AuroraBudgetType.receiptTitle,
        ),
        SizedBox(height: a.of(AuroraSpacing.space1)),
        Text(
          widget.projectName.toUpperCase(),
          textAlign: TextAlign.center,
          style: AuroraType.meta,
        ),
        SizedBox(height: a.of(AuroraSpacing.space7)),
        const BudgetDashedRule(),
        SizedBox(height: a.of(AuroraSpacing.space6)),
        // C9: every row stays built; the search decides which show.
        if (_mode == ReceiptMode.byTrip)
          AuroraResortList<ReceiptTripView>(
            items: _model.trips,
            keyOf: (t) => t.id,
            isVisible: (t) => t.visible,
            builder: (context, t) => AuroraRowEnterOnce(
              active: t.id == _enterTrip,
              child: Padding(
                padding: EdgeInsets.only(bottom: a.of(AuroraSpacing.space5)),
                child: BudgetTripSection(
                  view: t,
                  open: _model.searching || _open.contains(t.id),
                  onToggle: () => setState(() {
                    if (!_open.remove(t.id)) _open.add(t.id);
                  }),
                  onEditLine: widget.onEditLine,
                  enterLineId: t.id == _enterTrip ? null : _enterLine,
                ),
              ),
            ),
          )
        else ...[
          AuroraResortList<ReceiptItemView>(
            items: _model.itemRows,
            keyOf: (r) => r.group.key,
            isVisible: (r) => r.visible,
            builder: (context, r) => BudgetItemGroupRow(view: r),
          ),
          if (_model.hiddenItems.isNotEmpty) _smaller(context),
        ],
        if (_model.noMatch)
          Padding(
            padding: EdgeInsets.symmetric(vertical: a.of(AuroraSpacing.space7)),
            child: Text(
              BudgetCopy.noMatch(_query.trim()),
              textAlign: TextAlign.center,
              style: AuroraType.bodyLg,
            ),
          ),
        SizedBox(height: a.of(AuroraSpacing.space5)),
        BudgetReceiptTotals(
          totals: _model.totals,
          left: _model.leftOfBudget,
          searching: _model.searching,
        ),
      ],
    );
  }

  Widget _smaller(BuildContext context) {
    final a = context.aurora;
    final hidden = _model.hiddenItems;
    final money = hidden.fold<double>(0, (s, g) => s + g.total);
    return Padding(
      padding: EdgeInsets.only(top: a.of(AuroraSpacing.space4)),
      child: BudgetDashedBox(
        padding: a.all(AuroraSpacing.space6),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                BudgetCopy.smallerItems(hidden.length),
                style: AuroraBudgetType.lineName,
              ),
            ),
            Flexible(
              child: Text(
                BudgetFormat.money2(money),
                textAlign: TextAlign.right,
                style: AuroraBudgetType.lineAmount,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
