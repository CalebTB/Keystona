import 'package:flutter/material.dart';

import '../../../core/theme/aurora_projects_people_docs.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';

/// Eyebrow (the project), page title and an optional tracked meta line.
class ProjdocHeader extends StatelessWidget {
  const ProjdocHeader({
    super.key,
    required this.eyebrow,
    required this.title,
    this.meta,
  });

  final String eyebrow;
  final String title;
  final String? meta;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          eyebrow.toUpperCase(),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AuroraType.label,
        ),
        SizedBox(height: a.of(AuroraSpacing.space2)),
        Semantics(
          header: true,
          child: Text(title, style: AuroraPeopleType.pageTitle),
        ),
        if (meta != null) ...[
          SizedBox(height: a.of(AuroraSpacing.space3)),
          Text(meta!, style: AuroraType.meta),
        ],
      ],
    );
  }
}
