import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_report_b.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_sizes.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/widgets/aurora/aurora_pressable.dart';
import '../../models/report_config.dart';
import '../../report_builder_copy.dart';

/// "The actual documents": three stacked radio cards (selected = 2 pt ink
/// border and a filled dot).
class ReportDocumentsPicker extends StatelessWidget {
  const ReportDocumentsPicker({
    super.key,
    required this.selected,
    required this.onSelect,
  });

  final ReportAttachments selected;
  final ValueChanged<ReportAttachments> onSelect;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: a.of(AuroraSpacing.space2),
      children: [
        for (final entry in ReportBuilderCopy.documents.entries)
          _DocumentCard(
            key: ValueKey(entry.key),
            title: entry.value.$1,
            sub: entry.value.$2,
            selected: entry.key == selected,
            onTap: () => onSelect(entry.key),
          ),
      ],
    );
  }
}

class _DocumentCard extends StatelessWidget {
  const _DocumentCard({
    super.key,
    required this.title,
    required this.sub,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String sub;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      label: '$title, $sub',
      excludeSemantics: true,
      child: AuroraPressable(
        onTap: onTap,
        child: Container(
          constraints: BoxConstraints(
            minHeight: a.minControl(AuroraSizes.minTouch),
          ),
          padding: a.all(AuroraSpacing.space6),
          decoration: BoxDecoration(
            borderRadius: AuroraRadius.xl,
            border: Border.all(
              color: selected ? AuroraColors.ink : AuroraColors.inkBorder,
              width: selected
                  ? AuroraReportBSizes.selectedBorder
                  : AuroraBorders.regular,
            ),
          ),
          child: Row(
            spacing: a.of(AuroraSpacing.space5),
            children: [
              _Radio(selected: selected),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: a.of(AuroraSpacing.space1),
                  children: [
                    Text(title, style: AuroraReportBType.cardTitle),
                    Text(sub, style: AuroraReportBType.cardSub),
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

class _Radio extends StatelessWidget {
  const _Radio({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Container(
      width: a.of(AuroraReportBSizes.radioOuter),
      height: a.of(AuroraReportBSizes.radioOuter),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? AuroraColors.ink : AuroraColors.inkCheckBorder,
          width: AuroraBorders.emphasis,
        ),
      ),
      child: selected
          ? Container(
              width: a.of(AuroraReportBSizes.radioDot),
              height: a.of(AuroraReportBSizes.radioDot),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AuroraColors.ink,
              ),
            )
          : null,
    );
  }
}
