import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/motion/motion_flags.dart';
import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_motion.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_tasks_a.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../tasks_copy.dart';
import 'year_copy.dart';
import 'year_systems.dart';

/// "Search or pick a system" on All tasks (D1). Typing, or tapping the field,
/// drops the matching systems with their task counts (50 ms apart); picking
/// one turns the field into a chip with an x that puts everything back.
///
/// Free text still narrows the list (debounced), as before.
class YearSystemField extends StatefulWidget {
  const YearSystemField({
    super.key,
    required this.systems,
    required this.allCount,
    required this.picked,
    required this.onPick,
    required this.onQuery,
  });

  final List<YearSystem> systems;

  /// Tasks across every system, for the "All systems" row.
  final int allCount;

  /// The chosen system's name; null when none.
  final String? picked;

  /// A system, or null for "All systems" and for the chip's x.
  final ValueChanged<String?> onPick;
  final ValueChanged<String> onQuery;

  @override
  State<YearSystemField> createState() => _YearSystemFieldState();
}

class _YearSystemFieldState extends State<YearSystemField>
    with SingleTickerProviderStateMixin {
  final _controller = TextEditingController();
  final _focus = FocusNode();
  Timer? _debounce;
  late final AnimationController _drop;
  String _text = '';

  @override
  void initState() {
    super.initState();
    _drop = AnimationController(vsync: this);
    _focus.addListener(_onFocus);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _focus.dispose();
    _controller.dispose();
    _drop.dispose();
    super.dispose();
  }

  void _onFocus() {
    setState(() {});
    if (_focus.hasFocus) _replay();
  }

  void _onChanged(String text) {
    setState(() => _text = text);
    _replay();
    _debounce?.cancel();
    _debounce = Timer(AuroraMotion.searchDebounce, () => widget.onQuery(text));
  }

  List<YearSystem> get _matches {
    final needle = _text.trim().toLowerCase();
    return [
      for (final s in widget.systems)
        if (needle.isEmpty || s.name.toLowerCase().contains(needle)) s,
    ];
  }

  Duration get _dropDuration =>
      AuroraMotionYear.suggestionIn +
      AuroraMotionYear.suggestionStagger *
          (AuroraMotionYear.suggestionStaggerCap - 1);

  void _replay() {
    final motion = AuroraMotion.of(context);
    _drop.duration = motion.duration(_dropDuration, group: MotionGroup.stagger);
    _drop.forward(from: motion.animates(MotionGroup.stagger) ? 0 : 1);
  }

  void _pick(String? name) {
    _debounce?.cancel();
    _controller.clear();
    _text = '';
    _focus.unfocus();
    widget.onQuery('');
    widget.onPick(name);
  }

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final picked = widget.picked;
    final open = picked == null && _focus.hasFocus;
    final matches = open ? _matches : const <YearSystem>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          textField: picked == null,
          label: TasksCopy.searchSemantics,
          child: Container(
            constraints: BoxConstraints(
              minHeight: a.minControl(AuroraSizes.minTouch),
            ),
            padding: a.symmetric(horizontal: AuroraSpacing.space6),
            decoration: BoxDecoration(
              borderRadius: AuroraRadius.md,
              border: Border.all(
                color: AuroraColors.inkBorder,
                width: AuroraBorders.regular,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.search,
                  size: a.of(AuroraTasksA.searchGlyph),
                  color: AuroraColors.inkPlaceholder,
                ),
                SizedBox(width: a.of(AuroraSpacing.space4)),
                Expanded(
                  child: picked != null
                      ? Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: _PickedChip(
                            name: picked,
                            onRemove: () => _pick(null),
                          ),
                        )
                      : TextField(
                          controller: _controller,
                          focusNode: _focus,
                          onChanged: _onChanged,
                          textInputAction: TextInputAction.search,
                          style: AuroraTasksAType.searchInput,
                          cursorColor: AuroraColors.cobalt,
                          decoration: InputDecoration(
                            isDense: true,
                            filled: false,
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            hintText: TasksCopy.searchHint,
                            hintStyle: AuroraTasksAType.searchHint,
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
        if (open && (matches.isNotEmpty || _text.isEmpty))
          Padding(
            padding: EdgeInsets.only(top: a.of(AuroraSpacing.space2)),
            child: _Suggestions(
              drop: _drop,
              rows: [
                for (final s in matches) (s.name, s.count, s.name),
                if (_text.trim().isEmpty)
                  (YearCopy.allSystems, widget.allCount, null),
              ],
              onPick: _pick,
            ),
          ),
      ],
    );
  }
}

class _PickedChip extends StatelessWidget {
  const _PickedChip({required this.name, required this.onRemove});

  final String name;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return AuroraPressable(
      onTap: onRemove,
      semanticLabel: YearCopy.removeSystem(name),
      enforceTouchTarget: true,
      child: Container(
        padding: EdgeInsetsDirectional.only(
          start: a.of(AuroraSpacing.space5),
          end: a.of(AuroraSpacing.space3),
        ),
        decoration: const BoxDecoration(
          color: AuroraColors.ink,
          borderRadius: AuroraRadius.full,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                name,
                overflow: TextOverflow.ellipsis,
                style: AuroraType.label.copyWith(color: AuroraColors.paper),
              ),
            ),
            SizedBox(width: a.of(AuroraSpacing.space2)),
            Icon(
              Icons.close_rounded,
              size: a.of(AuroraIconSizes.sm),
              color: AuroraColors.paper,
            ),
          ],
        ),
      ),
    );
  }
}

/// The dropped list. One controller; row `i` reads its own `Interval`, and rows
/// past the cap appear with the last one.
class _Suggestions extends StatelessWidget {
  const _Suggestions({
    required this.drop,
    required this.rows,
    required this.onPick,
  });

  final Animation<double> drop;

  /// (label, task count, system or null for all).
  final List<(String, int, String?)> rows;
  final ValueChanged<String?> onPick;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final total =
        (AuroraMotionYear.suggestionIn +
                AuroraMotionYear.suggestionStagger *
                    (AuroraMotionYear.suggestionStaggerCap - 1))
            .inMicroseconds;
    Interval interval(int i) {
      final capped = i < AuroraMotionYear.suggestionStaggerCap
          ? i
          : AuroraMotionYear.suggestionStaggerCap - 1;
      final start =
          (AuroraMotionYear.suggestionStagger * capped).inMicroseconds;
      return Interval(
        start / total,
        (start + AuroraMotionYear.suggestionIn.inMicroseconds) / total,
        curve: AuroraMotion.out,
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: AuroraColors.paper,
        borderRadius: AuroraRadius.md,
        border: Border.all(
          color: AuroraColors.inkBorder,
          width: AuroraBorders.regular,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < rows.length; i++)
            AnimatedBuilder(
              animation: drop,
              builder: (context, child) {
                final t = interval(i).transform(drop.value);
                return Opacity(
                  opacity: t,
                  child: Transform.translate(
                    offset: Offset(
                      0,
                      -a.of(AuroraMotionYear.suggestionRise) * (1 - t),
                    ),
                    child: child,
                  ),
                );
              },
              child: AuroraPressable(
                onTap: () => onPick(rows[i].$3),
                semanticLabel: YearCopy.pickSystem(rows[i].$1, rows[i].$2),
                enforceTouchTarget: true,
                child: Padding(
                  padding: a.symmetric(horizontal: AuroraSpacing.space6),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(rows[i].$1, style: AuroraType.label),
                      ),
                      SizedBox(width: a.of(AuroraSpacing.space3)),
                      Text(
                        YearCopy.taskCount(rows[i].$2),
                        style: AuroraType.meta,
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
