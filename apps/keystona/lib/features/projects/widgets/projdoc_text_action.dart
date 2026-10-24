import 'package:flutter/material.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_projects_people_docs.dart';
import '../../../core/widgets/aurora/aurora_pressable.dart';

/// A plain text action: "Edit" in a top bar, "All notes", or the red "Remove
/// from this project". Ink by default.
class ProjdocTextAction extends StatelessWidget {
  const ProjdocTextAction({
    super.key,
    required this.label,
    required this.onTap,
    this.color = AuroraColors.ink,
  });

  final String label;
  final VoidCallback? onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return AuroraPressable(
      onTap: onTap,
      semanticLabel: label,
      enforceTouchTarget: true,
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AuroraPeopleType.barAction.copyWith(color: color),
      ),
    );
  }
}
