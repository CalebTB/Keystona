import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../projects/providers/projects_provider.dart';
import '../models/report_config.dart';
import '../models/report_project_choices.dart';
import '../models/report_snapshot.dart';
import 'report_providers.dart';

part 'report_builder_data.g.dart';

/// Most project ids the server accepts in one config.
const int kReportMaxProjects = 50;

/// The record numbers (score, entries, suggestion, log size) for a property.
/// A glance-only build, so it is cheap. Used by the builder's record card and
/// the Home profile card.
@riverpod
Future<ReportGlance> reportRecord(Ref ref, String propertyId) async {
  const config = ReportConfig(
    sections: ReportSections(glance: true, systems: false, improvements: false),
    money: ReportMoney.none,
  );
  final snapshot = await ref
      .watch(reportRepositoryProvider)
      .build(propertyId, config);
  return snapshot.glance ?? const ReportGlance();
}

/// Projects the picker offers. The project list comes from the projects
/// feature; the documented counts come from a server build over all finished
/// ids, so they follow the report's own rules. Cancelled never appear.
@riverpod
Future<ReportProjectChoices> reportProjectChoices(
  Ref ref,
  String propertyId,
) async {
  final overviews = await ref.watch(projectsProvider.future);
  final finishedIds = [
    for (final o in overviews)
      if (o.project.status == 'completed') o.id,
  ].take(kReportMaxProjects).toList();

  final stillGoing = [
    for (final o in overviews)
      if (o.project.status == 'in_progress' || o.project.status == 'on_hold')
        ReportStillGoing(
          name: o.project.name,
          phase: o.project.currentPhaseIndex == null
              ? null
              : o.project.currentPhaseIndex! + 1,
          phaseTotal: o.phases.length,
        ),
  ];

  if (finishedIds.isEmpty) return ReportProjectChoices(stillGoing: stillGoing);

  final snapshot = await ref
      .watch(reportRepositoryProvider)
      .build(
        propertyId,
        ReportConfig(
          sections: const ReportSections(
            glance: false,
            systems: false,
            improvements: true,
          ),
          money: ReportMoney.every,
          projectIds: finishedIds,
        ),
      );
  final byId = {
    for (final e in snapshot.improvements ?? const <ProjectEntry>[]) e.id: e,
  };
  return ReportProjectChoices(
    finished: [
      for (final id in finishedIds)
        if (byId[id] != null) ReportProjectCandidate.fromEntry(byId[id]!),
    ],
    stillGoing: stillGoing,
  );
}
