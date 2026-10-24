import 'package:flutter/material.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_projects_shell.dart';
import '../../../core/theme/aurora_radius.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_sizes.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';
import '../../../core/widgets/aurora/aurora_pressable.dart';
import '../projects_copy.dart';
import 'project_section_label.dart';

/// "OR START FROM A TYPE": a 2-column grid of type tiles. Tapping one opens
/// the new project sheet with that type and its phases.
class ProjectsTypeTiles extends StatelessWidget {
  const ProjectsTypeTiles({super.key, required this.onPick});

  final ValueChanged<String> onPick;

  static const _icons = <String, IconData>{
    'bathroom_remodel': Icons.bathtub_outlined,
    'kitchen_remodel': Icons.kitchen_outlined,
    'deck_build': Icons.deck_outlined,
    'roofing': Icons.roofing_outlined,
    'flooring': Icons.grid_view_outlined,
    'painting': Icons.format_paint_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final tiles = ProjectsCopy.typeTiles;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const ProjectSectionLabel(ProjectsCopy.typesEyebrow),
        SizedBox(height: a.of(AuroraSpacing.space3)),
        for (var i = 0; i < tiles.length; i += 2) ...[
          if (i > 0) SizedBox(height: a.of(AuroraSpacing.space3)),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: _Tile(tile: tiles[i], onPick: onPick)),
                SizedBox(width: a.of(AuroraSpacing.space3)),
                Expanded(
                  child: i + 1 < tiles.length
                      ? _Tile(tile: tiles[i + 1], onPick: onPick)
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.tile, required this.onPick});

  final ({String label, String type}) tile;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return AuroraPressable(
      onTap: () => onPick(tile.type),
      semanticLabel: tile.label,
      child: Container(
        constraints: BoxConstraints(
          minHeight: a.minControl(AuroraProjectSizes.typeTileMin),
        ),
        padding: EdgeInsets.symmetric(horizontal: a.of(AuroraSpacing.space5)),
        decoration: BoxDecoration(
          borderRadius: AuroraRadius.lg,
          border: Border.all(
            color: AuroraColors.inkBorder,
            width: AuroraBorders.regular,
          ),
        ),
        child: Row(
          children: [
            Icon(
              ProjectsTypeTiles._icons[tile.type] ?? Icons.home_work_outlined,
              size: a.of(AuroraProjectSizes.typeTileGlyph),
              color: AuroraColors.cobalt,
            ),
            SizedBox(width: a.of(AuroraSpacing.space4)),
            Expanded(
              child: Text(tile.label, style: AuroraType.buttonSm),
            ),
          ],
        ),
      ),
    );
  }
}
