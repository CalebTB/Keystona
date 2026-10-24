import 'package:flutter/material.dart';

import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../models/project_photo.dart';
import '../../services/photo_grouping_service.dart';
import 'photo_grid_section.dart';

/// The Grid view: a block per phase, newest first.
class PhotosGridView extends StatelessWidget {
  const PhotosGridView({
    super.key,
    required this.sections,
    required this.expanded,
    required this.onPhotoTap,
    required this.onMore,
    required this.onAdd,
  });

  final List<PhotoSection> sections;

  /// Section ids whose "+N MORE" was opened.
  final Set<String?> expanded;
  final ValueChanged<ProjectPhoto> onPhotoTap;
  final ValueChanged<PhotoSection> onMore;
  final ValueChanged<PhotoSection> onAdd;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < sections.length; i++) ...[
          if (i > 0) SizedBox(height: a.of(AuroraSpacing.space8)),
          PhotoGridSection(
            key: ValueKey(sections[i].id),
            section: sections[i],
            expanded: expanded.contains(sections[i].id),
            firstSection: i == 0,
            onPhotoTap: onPhotoTap,
            onMore: () => onMore(sections[i]),
            onAdd: () => onAdd(sections[i]),
          ),
        ],
      ],
    );
  }
}
