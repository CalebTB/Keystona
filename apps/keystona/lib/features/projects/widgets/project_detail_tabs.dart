import 'package:flutter/material.dart';

import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../models/project.dart';
import '../projects_copy.dart';
import 'panels/budget_panel.dart';
import 'panels/phases_panel.dart';
import 'panels/photos_panel.dart';
import 'project_segmented_control.dart';

/// One panel, three views: Phases, Budget or Photos. The panels belong to
/// the phases, budget and photos tracks; this only switches between them.
class ProjectDetailTabs extends StatefulWidget {
  const ProjectDetailTabs({
    super.key,
    required this.project,
    this.phaseCount,
    this.photoCount,
  });

  final Project project;
  final int? phaseCount;
  final int? photoCount;

  @override
  State<ProjectDetailTabs> createState() => _ProjectDetailTabsState();
}

class _ProjectDetailTabsState extends State<ProjectDetailTabs> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ProjectSegmentedControl(
          labels: [
            ProjectsCopy.tabWithCount(ProjectsCopy.tabPhases, widget.phaseCount),
            ProjectsCopy.tabBudget,
            ProjectsCopy.tabWithCount(ProjectsCopy.tabPhotos, widget.photoCount),
          ],
          selected: _tab,
          onChanged: (i) => setState(() => _tab = i),
        ),
        SizedBox(height: a.of(AuroraSpacing.space4)),
        switch (_tab) {
          0 => PhasesPanel(project: widget.project),
          1 => BudgetPanel(project: widget.project),
          _ => PhotosPanel(project: widget.project),
        },
      ],
    );
  }
}
