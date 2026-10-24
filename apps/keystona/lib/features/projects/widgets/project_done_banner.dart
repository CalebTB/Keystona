import 'package:flutter/material.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_projects_shell.dart';
import '../../../core/theme/aurora_radius.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_sizes.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../projects_copy.dart';

/// The solid-lime "Done — and $260 under budget" banner (the win).
class ProjectDoneBanner extends StatelessWidget {
  const ProjectDoneBanner({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Container(
      padding: a.all(AuroraSpacing.space6),
      decoration: BoxDecoration(
        color: AuroraColors.lime,
        borderRadius: AuroraRadius.banner,
        border: Border.all(
          color: AuroraColors.olive,
          width: AuroraBorders.emphasis,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: a.of(AuroraProjectSizes.bannerIcon),
            height: a.of(AuroraProjectSizes.bannerIcon),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: AuroraColors.olive,
            ),
            child: Icon(
              Icons.emoji_events_outlined,
              size: a.of(AuroraProjectSizes.bannerIconGlyph),
              color: AuroraColors.lime,
            ),
          ),
          SizedBox(width: a.of(AuroraSpacing.space5)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AuroraProjectType.bannerTitle),
                SizedBox(height: a.of(AuroraSpacing.space1)),
                Text(
                  ProjectsCopy.bannerBody,
                  style: AuroraProjectType.bannerBody,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
