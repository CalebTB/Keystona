import 'package:flutter/material.dart';

import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../models/project.dart';
import '../projects_copy.dart';
import 'panels/contractors_panel.dart';
import 'panels/documents_panel.dart';
import 'panels/notes_panel.dart';
import 'project_group_card.dart';
import 'project_section_label.dart';

/// "MORE": contractors, notes and documents, each row owned by its panel.
class ProjectMoreSection extends StatelessWidget {
  const ProjectMoreSection({super.key, required this.project});

  final Project project;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const ProjectSectionLabel(ProjectsCopy.more),
        SizedBox(height: a.of(AuroraSpacing.space3)),
        ProjectGroupCard(
          children: [
            ContractorsPanel(project: project),
            NotesPanel(project: project),
            DocumentsPanel(project: project),
          ],
        ),
      ],
    );
  }
}
