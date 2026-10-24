import '../models/project.dart';
import '../models/project_phase.dart';
import '../projects_copy.dart';
import '../services/project_plan_service.dart';
import 'project_money.dart';

/// One row of the "start with these phases" list.
class FormPhaseRow {
  const FormPhaseRow(this.number, this.name, this.amount);
  final int number;
  final String name;

  /// "$780", or empty when no budget is given.
  final String amount;
}

/// The fields of the New project / Edit project form. Pure Dart: the screen
/// holds one and replaces it on every change; everything derived (validity,
/// the phase list, the help lines) lives here so it can be tested without
/// Flutter.
class ProjectFormValues {
  const ProjectFormValues({
    this.name = '',
    this.projectType,
    this.kind = 'renovation',
    this.who = 'mixed',
    this.start,
    this.end,
    this.budgetText = '',
    this.cushion = 10,
    this.systemId,
    this.applianceId,
    this.linkLabel,
  });

  final String name;

  /// A tile's `project_type` (bathroom_remodel...); null when not started
  /// from a type.
  final String? projectType;
  final String kind;

  /// `diy` | `contractor` | `mixed`.
  final String who;
  final DateTime? start;
  final DateTime? end;
  final String budgetText;
  final int cushion;
  final String? systemId;
  final String? applianceId;
  final String? linkLabel;

  /// Starting from a type tile: its kind and phase template.
  factory ProjectFormValues.fromType(String? type) => type == null
      ? const ProjectFormValues()
      : ProjectFormValues(
          projectType: type,
          kind: ProjectPlanService.kindForType(type),
        );

  factory ProjectFormValues.fromProject(Project p) => ProjectFormValues(
        name: p.name,
        projectType: p.projectType,
        kind: p.projectKind ?? ProjectPlanService.kindForType(p.projectType),
        who: p.workType,
        start: p.plannedStartDate,
        end: p.plannedEndDate,
        budgetText: p.estimatedBudget == null
            ? ''
            : ProjectMoney.whole(p.estimatedBudget!),
        cushion: 0,
        systemId: p.systemId,
        applianceId: p.applianceId,
      );

  static const _keep = Object();

  ProjectFormValues copyWith({
    String? name,
    String? kind,
    String? who,
    Object? start = _keep,
    Object? end = _keep,
    String? budgetText,
    int? cushion,
    Object? systemId = _keep,
    Object? applianceId = _keep,
    Object? linkLabel = _keep,
  }) =>
      ProjectFormValues(
        name: name ?? this.name,
        projectType: projectType,
        kind: kind ?? this.kind,
        who: who ?? this.who,
        start: identical(start, _keep) ? this.start : start as DateTime?,
        end: identical(end, _keep) ? this.end : end as DateTime?,
        budgetText: budgetText ?? this.budgetText,
        cushion: cushion ?? this.cushion,
        systemId: identical(systemId, _keep) ? this.systemId : systemId as String?,
        applianceId: identical(applianceId, _keep)
            ? this.applianceId
            : applianceId as String?,
        linkLabel:
            identical(linkLabel, _keep) ? this.linkLabel : linkLabel as String?,
      );

  // ── Validity ──────────────────────────────────────────────────────────────

  bool get hasName => name.trim().isNotEmpty;

  bool get budgetValid => ProjectMoney.isValidAmount(budgetText);

  bool get datesValid => !ProjectPlanService.endsBeforeStart(start, end);

  bool get canSave => hasName && budgetValid && datesValid;

  // ── Derived values ────────────────────────────────────────────────────────

  double? get budget => ProjectMoney.parse(budgetText);

  /// The `project_type` stored: the tile's, else one that fits the kind.
  String get typeToSave =>
      projectType ?? ProjectPlanService.typeForKind(kind);

  int get effectiveCushion => (budget ?? 0) > 0 ? cushion : 0;

  /// "6 WEEKS" under the finish field.
  String? get durationLabel => start == null || end == null || !datesValid
      ? null
      : ProjectsCopy.weeks(ProjectPlanService.durationLabel(start!, end!));

  /// "$650 SET ASIDE FOR SURPRISES · $5,850 TO PLAN WITH", or the rough
  /// number hint.
  String get cushionHelp {
    final total = budget;
    if (total == null || total <= 0) return ProjectsCopy.roughNumber;
    return ProjectsCopy.cushionHelp(
      ProjectMoney.whole(ProjectPlanService.cushionAmount(total, cushion)),
      ProjectMoney.whole(ProjectPlanService.planAmount(total, cushion)),
    );
  }

  /// The template phases with their guessed share of the plan amount.
  List<FormPhaseRow> get phaseRows {
    final template = ProjectPlanService.templateFor(kind);
    final total = budget;
    final amounts = total != null && total > 0
        ? ProjectPlanService.splitBudget(
            ProjectPlanService.planAmount(total, cushion),
            template,
          )
        : null;
    return [
      for (var i = 0; i < template.length; i++)
        FormPhaseRow(
          i + 1,
          template[i].name,
          amounts == null ? '' : ProjectMoney.whole(amounts[i]),
        ),
    ];
  }

  String get phaseHelp => ProjectsCopy.phaseHelp(kind);

  /// The phases to create with a new project (names, shares and dates).
  List<NewPhaseDraft> get phaseDrafts => ProjectPlanService.draftPhases(
        kind: kind,
        total: budget,
        cushionPercent: cushion,
        start: start,
        end: end,
      );

  /// Values for `ProjectsRepository.updateProject` (edit mode).
  Map<String, dynamic> toUpdate() => {
        'name': name.trim(),
        'project_kind': kind,
        'work_type': who,
        'planned_start_date': start,
        'planned_end_date': end,
        'estimated_budget': budget,
        'system_id': systemId,
        'appliance_id': applianceId,
      };
}
