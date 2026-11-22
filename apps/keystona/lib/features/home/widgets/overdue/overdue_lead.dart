import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_home_tab_c.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_button.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../home_copy.dart';
import '../../home_problem_copy.dart';
import '../../models/home_task.dart';
import '../../services/home_format.dart';
import 'completion_collapse.dart';

/// The top item of the overdue card: icon tile, "N DAYS OVERDUE" pill, title,
/// consequence, then Mark done (left) and Snooze (right).
class OverdueLead extends StatelessWidget {
  const OverdueLead({
    super.key,
    required this.task,
    required this.today,
    required this.progress,
    required this.onMarkDone,
    required this.onSnooze,
    required this.onOpen,
    required this.onMenu,
  });

  final HomeTask task;
  final DateTime today;
  final CompletionProgress progress;
  final VoidCallback onMarkDone;
  final VoidCallback onSnooze;
  final VoidCallback onOpen;
  final VoidCallback onMenu;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final description = task.description;
    final dim = 1 - progress.strike * (1 - AuroraHomeTabCOpacity.completedDim);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Opacity(
          opacity: dim,
          child: AuroraPressable(
            onTap: onOpen,
            onLongPress: onMenu,
            semanticLabel:
                '${task.name}. ${HomeFormat.overduePill(task, today)}',
            child: ExcludeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const _ItemTile(),
                      SizedBox(width: a.of(AuroraSpacing.space4)),
                      Flexible(
                        child: _Pill(
                          label: HomeFormat.overduePill(task, today),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: a.of(AuroraSpacing.space5)),
                  Text(
                    task.name,
                    style: AuroraHomeTabCType.leadTitle.copyWith(
                      decoration: progress.strike > 0
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                  ),
                  if (description != null && description.isNotEmpty) ...[
                    SizedBox(height: a.of(AuroraHomeTabCSizes.titleGap)),
                    Text(description, style: AuroraHomeTabCType.consequence),
                  ],
                ],
              ),
            ),
          ),
        ),
        SizedBox(height: a.of(AuroraSpacing.space5)),
        _Actions(
          done: progress.active,
          check: progress.check,
          onMarkDone: onMarkDone,
          onSnooze: onSnooze,
        ),
      ],
    );
  }
}

class _ItemTile extends StatelessWidget {
  const _ItemTile();

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Container(
      width: a.of(AuroraHomeTabCSizes.itemTile),
      height: a.of(AuroraHomeTabCSizes.itemTile),
      decoration: BoxDecoration(
        borderRadius: AuroraRadius.md,
        border: Border.all(
          color: AuroraColors.inkTileBorder,
          width: AuroraBorders.regular,
        ),
      ),
      child: Icon(
        Icons.home_outlined,
        size: a.of(AuroraHomeTabCSizes.itemTileGlyph),
        color: AuroraColors.ink,
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: a.of(AuroraHomeTabCSizes.pillPadH),
        vertical: a.of(AuroraHomeTabCSizes.pillPadV),
      ),
      decoration: BoxDecoration(
        borderRadius: AuroraRadius.full,
        border: Border.all(
          color: AuroraColors.coral,
          width: AuroraBorders.regular,
        ),
      ),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: AuroraHomeTabCType.pill,
      ),
    );
  }
}

/// Mark done and Snooze side by side; stacked when text is very large.
class _Actions extends StatelessWidget {
  const _Actions({
    required this.done,
    required this.check,
    required this.onMarkDone,
    required this.onSnooze,
  });

  final bool done;
  final double check;
  final VoidCallback onMarkDone;
  final VoidCallback onSnooze;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final primary = done
        ? _DoneButton(check: check)
        : PrimaryButton(
            label: HomeCopy.markDone,
            expand: true,
            onPressed: onMarkDone,
          );
    final secondary = SecondaryButton(
      label: HomeCopy.snooze,
      expand: false,
      onPressed: done ? null : onSnooze,
    );
    final stacked =
        MediaQuery.textScalerOf(context).scale(1) >=
        AuroraHomeTabCSizes.stackButtonsScale;
    if (stacked) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          primary,
          SizedBox(height: a.of(AuroraSpacing.space3)),
          SecondaryButton(
            label: HomeCopy.snooze,
            expand: true,
            onPressed: done ? null : onSnooze,
          ),
        ],
      );
    }
    return Row(
      children: [
        Expanded(child: primary),
        SizedBox(width: a.of(AuroraSpacing.space3)),
        secondary,
      ],
    );
  }
}

/// The lime pill the Mark done button turns into while the item checks off.
class _DoneButton extends StatelessWidget {
  const _DoneButton({required this.check});

  final double check;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Semantics(
      label: HomeProblemCopy.done,
      child: Container(
        constraints: BoxConstraints(
          minHeight: a.minControl(AuroraSizes.buttonHeight),
        ),
        decoration: const BoxDecoration(
          color: AuroraColors.lime,
          borderRadius: AuroraRadius.full,
        ),
        child: ExcludeSemantics(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Transform.scale(
                scale: check,
                child: Icon(
                  Icons.check_rounded,
                  size: a.of(AuroraHomeTabCSizes.doneCheck),
                  color: AuroraColors.limeDeep,
                ),
              ),
              SizedBox(width: a.of(AuroraSpacing.space2)),
              Text(
                HomeProblemCopy.done,
                style: AuroraType.button.copyWith(color: AuroraColors.limeDeep),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
