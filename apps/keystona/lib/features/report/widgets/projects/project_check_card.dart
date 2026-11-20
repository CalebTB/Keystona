import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_report_b.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/theme/aurora_typography.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../../home_profile/home_profile_format.dart';
import '../../models/report_project_choices.dart';
import '../../report_builder_copy.dart';
import '../../report_project_format.dart';

/// A checkbox card for one finished project: name and cost, the mono meta
/// line, how much is documented (or OWNER-REPORTED) and, when an
/// owner-reported job is left out, why.
class ProjectCheckCard extends StatelessWidget {
  const ProjectCheckCard({
    super.key,
    required this.project,
    required this.checked,
    required this.onChanged,
  });

  final ReportProjectCandidate project;
  final bool checked;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final documented = ReportProjectFormat.documented(project);
    final cost = project.cost;
    return Semantics(
      checked: checked,
      label: project.name,
      excludeSemantics: true,
      child: AuroraPressable(
        onTap: () => onChanged(!checked),
        child: Container(
          constraints: BoxConstraints(
            minHeight: a.minControl(AuroraSizes.minTouch),
          ),
          padding: a.all(AuroraSpacing.space6),
          decoration: BoxDecoration(
            borderRadius: AuroraRadius.xl,
            border: Border.all(
              color: checked ? AuroraColors.ink : AuroraColors.inkBorder,
              width: checked ? AuroraBorders.emphasis : AuroraBorders.regular,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: a.of(AuroraSpacing.space5),
            children: [
              _Box(checked: checked),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: a.of(AuroraSpacing.space1),
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: a.of(AuroraSpacing.space3),
                      children: [
                        Expanded(
                          child: Text(
                            project.name,
                            style: AuroraType.h3.copyWith(
                              color: checked
                                  ? AuroraColors.ink
                                  : AuroraColors.inkSubtle,
                            ),
                          ),
                        ),
                        if (cost != null)
                          Text(
                            HomeFormat.money(cost),
                            textAlign: TextAlign.end,
                            style: AuroraReportBType.cost,
                          ),
                      ],
                    ),
                    Text(
                      ReportProjectFormat.meta(project),
                      style: AuroraType.meta,
                    ),
                    if (documented != null)
                      Text(documented, style: AuroraReportBType.documented)
                    else
                      Text(
                        ReportBuilderCopy.ownerReported,
                        style: AuroraType.meta.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    if (!checked && documented == null)
                      Text(
                        ReportBuilderCopy.padded,
                        style: AuroraReportBType.hint,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Box extends StatelessWidget {
  const _Box({required this.checked});

  final bool checked;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final side = a.of(AuroraReportBSizes.checkBox);
    return Container(
      width: side,
      height: side,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: checked ? AuroraColors.cobalt : AuroraColors.paper,
        borderRadius: BorderRadius.circular(
          a.of(AuroraReportBSizes.checkBoxRadius),
        ),
        border: checked
            ? null
            : Border.all(
                color: AuroraColors.inkCheckBorder,
                width: AuroraBorders.emphasis,
              ),
      ),
      child: checked
          ? Icon(
              Icons.check,
              size: a.of(AuroraReportBSizes.checkGlyph),
              color: AuroraColors.paper,
            )
          : null,
    );
  }
}
