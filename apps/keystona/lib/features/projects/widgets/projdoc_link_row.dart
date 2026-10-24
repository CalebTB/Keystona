import 'package:flutter/material.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_projects_people_docs.dart';
import '../../../core/theme/aurora_radius.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_sizes.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';
import '../../../core/widgets/aurora/aurora_pressable.dart';
import '../project_documents_copy.dart';

/// One document in the Link documents list: icon, name, a tracked note and a
/// checkbox. A document already on the project is locked: lime check and
/// "ALREADY ON THIS PROJECT".
class ProjdocLinkRow extends StatelessWidget {
  const ProjdocLinkRow({
    super.key,
    required this.icon,
    required this.name,
    required this.meta,
    required this.checked,
    required this.locked,
    required this.onTap,
  });

  final IconData icon;
  final String name;
  final String meta;
  final bool checked;
  final bool locked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return AuroraPressable(
      onTap: locked ? null : onTap,
      selected: checked || locked,
      semanticLabel: locked
          ? '$name, ${ProjectDocumentsCopy.alreadyOnProject}'
          : name,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: a.minControl(AuroraPeopleSizes.linkRowMin),
        ),
        child: Padding(
          padding: a.symmetric(
            horizontal: AuroraSpacing.space6,
            vertical: AuroraSpacing.space5,
          ),
          child: Row(
            children: [
              Container(
                width: a.of(AuroraPeopleSizes.linkIcon),
                height: a.of(AuroraPeopleSizes.linkIcon),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: AuroraRadius.md,
                  border: Border.all(
                    color: AuroraColors.inkTileBorder,
                    width: AuroraBorders.regular,
                  ),
                ),
                child: Icon(
                  icon,
                  size: a.of(AuroraIconSizes.md),
                  color: AuroraColors.ink,
                ),
              ),
              SizedBox(width: a.of(AuroraSpacing.space6)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AuroraPeopleType.cardTitle,
                    ),
                    SizedBox(height: a.of(AuroraSpacing.space1)),
                    Text(
                      locked ? ProjectDocumentsCopy.alreadyOnProject : meta,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AuroraType.meta.copyWith(
                        color: locked ? AuroraColors.limeDeep : null,
                        fontWeight: locked ? FontWeight.w700 : null,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: a.of(AuroraSpacing.space4)),
              _Box(checked: checked, locked: locked),
            ],
          ),
        ),
      ),
    );
  }
}

class _Box extends StatelessWidget {
  const _Box({required this.checked, required this.locked});

  final bool checked;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final on = checked || locked;
    final Color fill = !on
        ? AuroraColors.paper
        : (locked ? AuroraColors.lime : AuroraColors.cobalt);
    final Color border = !on
        ? AuroraColors.inkCheckBorder
        : (locked ? AuroraColors.limeDeep : AuroraColors.cobalt);
    return Container(
      width: a.of(AuroraPeopleSizes.checkbox),
      height: a.of(AuroraPeopleSizes.checkbox),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: AuroraRadius.sm,
        border: Border.all(color: border, width: AuroraBorders.emphasis),
      ),
      child: on
          ? Icon(
              Icons.check,
              size: a.of(AuroraIconSizes.sm),
              color: locked ? AuroraColors.limeDeep : AuroraColors.paper,
            )
          : null,
    );
  }
}
