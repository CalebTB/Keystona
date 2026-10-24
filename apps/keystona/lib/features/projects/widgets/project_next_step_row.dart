import 'package:flutter/material.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_projects_shell.dart';
import '../../../core/theme/aurora_radius.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_sizes.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';
import '../../../core/widgets/aurora/aurora_pressable.dart';
import '../presenters/project_detail_view.dart';
import '../projects_copy.dart';
import 'project_pill.dart';
import 'project_section_label.dart';
import '../services/project_status_service.dart';

/// The project's own Next step: a coral-outlined card with a hollow circle
/// that marks it done (strikethrough, lime check, a DONE chip).
class ProjectNextStepRow extends StatelessWidget {
  const ProjectNextStepRow({
    super.key,
    required this.view,
    required this.done,
    required this.onToggle,
    required this.onTap,
  });

  final NextStepView view;
  final bool done;

  /// Ticks a stored step; derived steps open their phase instead.
  final VoidCallback onToggle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const ProjectSectionLabel(ProjectsCopy.nextStep),
        SizedBox(height: a.of(AuroraSpacing.space3)),
        DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            borderRadius: AuroraRadius.xl,
            border: Border.all(
              color: AuroraColors.coral,
              width: AuroraBorders.emphasis,
            ),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: a.minControl(AuroraProjectSizes.stepCardMin),
            ),
            child: Row(
              children: [
                SizedBox(width: a.of(AuroraSpacing.space1)),
                AuroraPressable(
                  onTap: onToggle,
                  enforceTouchTarget: true,
                  semanticLabel: done
                      ? ProjectsCopy.markNotDone(view.title)
                      : ProjectsCopy.markDone(view.title),
                  child: _Circle(done: done),
                ),
                SizedBox(width: a.of(AuroraSpacing.space2)),
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: onTap,
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        vertical: a.of(AuroraSpacing.space3),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            view.title,
                            style: AuroraType.rowTitle.copyWith(
                              decoration:
                                  done ? TextDecoration.lineThrough : null,
                              color: done
                                  ? AuroraColors.inkPlaceholder
                                  : AuroraColors.ink,
                            ),
                          ),
                          SizedBox(height: a.of(AuroraSpacing.space1)),
                          Text(view.meta, style: AuroraType.meta),
                        ],
                      ),
                    ),
                  ),
                ),
                if (done)
                  const ProjectPill(ProjectsCopy.stepDone)
                else if (view.chip != null)
                  ProjectPill(view.chip!, tone: StatusTone.coral),
                SizedBox(width: a.of(AuroraSpacing.space6)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Circle extends StatelessWidget {
  const _Circle({required this.done});
  final bool done;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final size = a.of(AuroraProjectSizes.stepCircle);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: done ? AuroraColors.olive : null,
        border: Border.all(
          color: done ? AuroraColors.olive : AuroraColors.coral,
          width: AuroraBorders.emphasis,
        ),
      ),
      child: done
          ? Icon(
              Icons.check_rounded,
              size: a.of(AuroraIconSizes.sm),
              color: AuroraColors.lime,
            )
          : null,
    );
  }
}
