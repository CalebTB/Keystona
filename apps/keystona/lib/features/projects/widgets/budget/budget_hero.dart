import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_motion.dart';
import '../../../../core/theme/aurora_projects_budget.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../models/project_budget_summary.dart';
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

  @override
  State<BudgetHero> createState() => _BudgetHeroState();
}

class _BudgetHeroState extends State<BudgetHero>
    with SingleTickerProviderStateMixin {
  late final AnimationController _count = AnimationController(vsync: this);
  Animation<double>? _tween;
  bool _popChip = false;

  String get amount => widget.amount;
  String get ofLabel => widget.ofLabel;
  double get fraction => widget.fraction;
  BudgetTone get tone => widget.tone;
  String get meta => widget.meta;
  Widget? get chip => widget.chip;
  bool get showBar => widget.showBar;

  static final _digits = RegExp(r'\d[\d,]*');

  static int? _value(String text) {
    final m = _digits.firstMatch(text);
    return m == null ? null : int.tryParse(m.group(0)!.replaceAll(',', ''));
  }

  static String _group(int v) => v.toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => ',',
  );

  /// "$8,420" with the number swapped for [v], so the format stays the model's.
  String _shown(int v) => amount.replaceFirst(_digits, _group(v));

  @override
  void didUpdateWidget(BudgetHero old) {
    super.didUpdateWidget(old);
    _popChip = old.chip == null && widget.chip != null;
    final from = _value(old.amount);
    final to = _value(widget.amount);
    if (from == null || to == null || from == to) return;
    final motion = AuroraMotion.of(context);
    if (!motion.animates()) return;
    // C2: the total counts up (or down) in step with the bar.
    _tween = Tween<double>(
      begin: from.toDouble(),
      end: to.toDouble(),
    ).animate(CurvedAnimation(parent: _count, curve: AuroraMotion.out));
    _count.duration = AuroraMotionProjects.budgetGrow;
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
    final amountColor = tone == BudgetTone.over
        ? BudgetPalette.text(tone)
        : AuroraBudgetType.heroAmount.color;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.end,
          spacing: a.of(AuroraSpacing.space3),
          children: [
            AnimatedBuilder(
              animation: _count,
              builder: (_, _) {
                final t = _tween;
                final live = t != null && _count.isAnimating;
                return Text(
                  live ? _shown(t.value.round()) : amount,
                  style: AuroraBudgetType.heroAmount.copyWith(
                    color: amountColor,
                  ),
                );
              },
            ),
            Text(ofLabel, style: AuroraBudgetType.heroOf),
          ],
        ),
        if (showBar) ...[
          SizedBox(height: a.of(AuroraSpacing.space5)),
          BudgetBar(
            fraction: fraction,
            tone: tone,
            hero: true,
            trackKey: widget.barKey,
          ),
        ],
        SizedBox(height: a.of(AuroraSpacing.space3)),
        Wrap(
          spacing: a.of(AuroraSpacing.space5),
          runSpacing: a.of(AuroraSpacing.space3),
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(meta, style: AuroraType.meta),
            if (chip != null)
              _ChipPop(key: ValueKey(_popChip), pop: _popChip, child: chip!),
          ],
        ),
      ],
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
