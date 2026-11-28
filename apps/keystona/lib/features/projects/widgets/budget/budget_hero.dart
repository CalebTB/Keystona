import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_motion.dart';
import '../../../../core/theme/aurora_projects_budget.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../models/project_budget_summary.dart';
import '../../services/project_budget_service.dart';
import 'budget_bar.dart';
import 'budget_palette.dart';

/// The big money line: "$8,420 of $14,500", its bar, then a meta line and
/// an optional status chip. [amountTone] colors the amount ("coral when
/// over").
class BudgetHero extends StatefulWidget {
  const BudgetHero({
    super.key,
    required this.amount,
    required this.ofLabel,
    required this.fraction,
    required this.tone,
    required this.meta,
    this.chip,
    this.showBar = true,
    this.barKey,
    this.spent,
    this.total,
  });

  final String amount;
  final String ofLabel;
  final double fraction;
  final BudgetTone tone;
  final String meta;
  final Widget? chip;
  final bool showBar;

  /// Key on the bar's track (the C2 receipt flies to its end).
  final GlobalKey? barKey;

  /// The money behind [amount] and the budget behind [ofLabel]. With both,
  /// the over-budget look (coral number and bar, the over chip, "OVER" in the
  /// meta line) waits until the counted amount crosses the budget (C2).
  final double? spent;
  final double? total;

  @override
  State<BudgetHero> createState() => _BudgetHeroState();
}

/// What the hero showed before an update: where the count and the bar start,
/// and the look kept until the count crosses the budget.
class _Before {
  const _Before({
    required this.spent,
    required this.fraction,
    required this.tone,
    required this.meta,
    required this.chip,
  });

  final double spent;
  final double fraction;
  final BudgetTone tone;
  final String meta;
  final Widget? chip;
}

class _BudgetHeroState extends State<BudgetHero>
    with SingleTickerProviderStateMixin {
  late final AnimationController _count = AnimationController(
    vsync: this,
    duration: AuroraMotionProjects.budgetGrow,
  );

  _Before? _before;
  bool _animating = false;

  /// Whether the last tick had the count past the budget (the over look on).
  bool _wasCrossed = true;

  /// The chip pops (scale / fade) when it appears after an expense; a new
  /// [_popRun] restarts it.
  bool _popChip = false;
  int _popRun = 0;

  static final _digits = RegExp(r'\d[\d,]*');

  static int? _value(String text) {
    final m = _digits.firstMatch(text);
    return m == null ? null : int.tryParse(m.group(0)!.replaceAll(',', ''));
  }

  static double? _spentOf(BudgetHero w) =>
      w.spent ?? _value(w.amount)?.toDouble();

  static String _group(int v) => v.toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => ',',
  );

  /// "$8,420" with the number swapped for [v], so the format stays the model's.
  String _shown(int v) => widget.amount.replaceFirst(_digits, _group(v));

  @override
  void initState() {
    super.initState();
    _count
      ..addListener(_onTick)
      ..addStatusListener((s) {
        if (s == AnimationStatus.completed && mounted) {
          setState(() => _animating = false);
        }
      });
  }

  // ── What is on screen at this instant, for a given target [w] ──────────

  double get _t => AuroraMotion.out.transform(_count.value);

  double _spentAt(BudgetHero w) {
    final to = _spentOf(w) ?? 0;
    final before = _before;
    if (!_animating || before == null) return to;
    return before.spent + (to - before.spent) * _t;
  }

  double _fractionAt(BudgetHero w) {
    final before = _before;
    if (!_animating || before == null) return w.fraction;
    return before.fraction + (w.fraction - before.fraction) * _t;
  }

  /// The update moves the tone into or out of "over" and knows the budget:
  /// the over look waits for the counted amount to cross it.
  bool _gatedFor(BudgetHero w) {
    final before = _before;
    return _animating &&
        before != null &&
        w.total != null &&
        (before.tone == BudgetTone.over) != (w.tone == BudgetTone.over);
  }

  bool _overAt(BudgetHero w) =>
      ProjectBudgetService.toCents(_spentAt(w)) >
      ProjectBudgetService.toCents(w.total ?? 0);

  /// The count is on the update's side of the budget (always true when the
  /// update does not cross it).
  bool _crossedFor(BudgetHero w) =>
      !_gatedFor(w) || (w.tone == BudgetTone.over) == _overAt(w);

  BudgetTone _toneFor(BudgetHero w) {
    if (!_gatedFor(w)) return w.tone;
    if (_overAt(w)) return BudgetTone.over;
    return w.tone == BudgetTone.over ? _before!.tone : w.tone;
  }

  String _metaFor(BudgetHero w) =>
      _crossedFor(w) ? w.meta : _before!.meta;

  Widget? _chipFor(BudgetHero w) =>
      _crossedFor(w) ? w.chip : _before!.chip;

  void _onTick() {
    if (!_gatedFor(widget)) return;
    final crossed = _crossedFor(widget);
    if (crossed == _wasCrossed) return;
    setState(() {
      _wasCrossed = crossed;
      if (crossed && widget.chip != null) {
        _popChip = true;
        _popRun++;
      }
    });
  }

  @override
  void didUpdateWidget(BudgetHero old) {
    super.didUpdateWidget(old);
    final to = _spentOf(widget);
    final same =
        _spentOf(old) == to &&
        old.fraction == widget.fraction &&
        old.tone == widget.tone &&
        old.meta == widget.meta;
    if (same) return; // a rebuild, not a new expense
    final onScreen = _Before(
      spent: _spentAt(old),
      fraction: _fractionAt(old),
      tone: _toneFor(old),
      meta: _metaFor(old),
      chip: _chipFor(old),
    );
    _popChip = false;
    if (to == null || !AuroraMotion.of(context).animates()) {
      _count.stop();
      _animating = false;
      _before = null;
      return;
    }
    // C2: the total counts up (or down) in step with the bar.
    _before = onScreen;
    _animating = true;
    _wasCrossed = !_gatedFor(widget);
    if (!_gatedFor(widget) && old.chip == null && widget.chip != null) {
      _popChip = true;
      _popRun++;
    }
    _count.forward(from: 0);
  }

  @override
  void dispose() {
    _count.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return AnimatedBuilder(
      animation: _count,
      builder: (_, _) {
        final tone = _toneFor(widget);
        final chip = _chipFor(widget);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.end,
              spacing: a.of(AuroraSpacing.space3),
              children: [
                Text(
                  _animating
                      ? _shown(_spentAt(widget).round())
                      : widget.amount,
                  style: AuroraBudgetType.heroAmount.copyWith(
                    color: tone == BudgetTone.over
                        ? BudgetPalette.text(tone)
                        : AuroraBudgetType.heroAmount.color,
                  ),
                ),
                Text(widget.ofLabel, style: AuroraBudgetType.heroOf),
              ],
            ),
            if (widget.showBar) ...[
              SizedBox(height: a.of(AuroraSpacing.space5)),
              BudgetBar(
                fraction: _fractionAt(widget),
                tone: tone,
                hero: true,
                trackKey: widget.barKey,
                // While counting, the hero drives the bar so its colour can
                // turn at the crossing.
                driven: _animating,
                colorDuration: _gatedFor(widget)
                    ? AuroraMotion.standard
                    : AuroraMotionProjects.budgetGrow,
              ),
            ],
            SizedBox(height: a.of(AuroraSpacing.space3)),
            Wrap(
              spacing: a.of(AuroraSpacing.space5),
              runSpacing: a.of(AuroraSpacing.space3),
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(_metaFor(widget), style: AuroraType.meta),
                if (chip != null)
                  _ChipPop(key: ValueKey(_popRun), pop: _popChip, child: chip),
              ],
            ),
          ],
        );
      },
    );
  }
}

/// C2 (MmBudget `c13`): the chip pops in from 60% with a small overshoot when
/// it appears after an expense; otherwise it is simply there.
class _ChipPop extends StatelessWidget {
  const _ChipPop({super.key, required this.pop, required this.child});

  final bool pop;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final motion = AuroraMotion.of(context);
    if (!pop || !motion.animates()) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(
        begin: AuroraMotionProjects.budgetChipStartScale,
        end: AuroraMotionProjects.budgetChipEndScale,
      ),
      duration: AuroraMotion.row,
      curve: AuroraMotion.overshoot,
      builder: (_, scale, child) => Transform.scale(scale: scale, child: child),
      child: child,
    );
  }
}
