import 'package:flutter/material.dart';

import '../../models/report_config.dart';
import '../../report_builder_copy.dart';
import '../../services/report_presets.dart';
import 'builder_row_group.dart';
import 'report_section_row.dart';

/// The six section rows. [logEntries] fills "· 47 entries"; [improvementsSub]
/// is the Improvements line ("3 of 4 finished · you pick").
class ReportSectionsGroup extends StatelessWidget {
  const ReportSectionsGroup({
    super.key,
    required this.config,
    required this.improvementsSub,
    required this.onToggle,
    required this.onChooseProjects,
    this.logEntries,
  });

  final ReportConfig config;
  final String improvementsSub;
  final int? logEntries;
  final void Function(ReportSection section, bool on) onToggle;
  final VoidCallback onChooseProjects;

  @override
  Widget build(BuildContext context) {
    ReportSectionRow row(
      ReportSection section,
      String title,
      String sub, {
      bool choose = false,
    }) => ReportSectionRow(
      key: ValueKey(section),
      title: title,
      sub: sub,
      pages: ReportPresets.sectionPages[section]!,
      on: ReportPresets.isOn(config.sections, section),
      onChanged: (on) => onToggle(section, on),
      chooseLabel: choose ? ReportBuilderCopy.chooseProjects : null,
      onChoose: choose ? onChooseProjects : null,
    );
    return BuilderRowGroup(
      children: [
        row(
          ReportSection.glance,
          ReportBuilderCopy.glanceTitle,
          ReportBuilderCopy.glanceSub,
        ),
        row(
          ReportSection.systems,
          ReportBuilderCopy.systemsTitle,
          ReportBuilderCopy.systemsSub,
        ),
        row(
          ReportSection.improvements,
          ReportBuilderCopy.improvementsTitle,
          improvementsSub,
          choose: true,
        ),
        row(
          ReportSection.log,
          ReportBuilderCopy.logTitle,
          ReportBuilderCopy.logSub(logEntries),
        ),
        row(
          ReportSection.belongings,
          ReportBuilderCopy.belongingsTitle,
          ReportBuilderCopy.belongingsSub,
        ),
        row(
          ReportSection.emergency,
          ReportBuilderCopy.emergencyTitle,
          ReportBuilderCopy.emergencySub,
        ),
      ],
    );
  }
}
