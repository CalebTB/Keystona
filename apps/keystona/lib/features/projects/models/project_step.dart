// ignore_for_file: invalid_annotation_target
import 'package:freezed_annotation/freezed_annotation.dart';

part 'project_step.freezed.dart';
part 'project_step.g.dart';

/// A user-made next step on a project (`project_steps`): a decision or a
/// to-do, optionally tied to a phase and a contractor.
@freezed
abstract class ProjectStep with _$ProjectStep {
  const ProjectStep._();

  const factory ProjectStep({
    required String id,
    required String projectId,
    String? phaseId,
    required String userId,
    required String title,

    /// 'decision' | 'todo'.
    @Default('todo') String kind,
    DateTime? dueDate,
    DateTime? doneAt,
    String? contactId,
    DateTime? snoozedUntil,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _ProjectStep;

  factory ProjectStep.fromJson(Map<String, dynamic> json) =>
      _$ProjectStepFromJson(json);

  bool get isDone => doneAt != null;
}

enum NextStepSource { stored, derived }

/// What a derived step is about (stored steps use decision / todo).
abstract final class NextStepKinds {
  static const decision = 'decision';
  static const todo = 'todo';
  static const missedStart = 'missed_start';
  static const overduePhase = 'overdue_phase';
  static const balanceDue = 'balance_due';
}

/// One entry for a Next step card: a stored [ProjectStep] or a step derived
/// from the project's data (never stored).
class NextStep {
  const NextStep({
    required this.source,
    required this.kind,
    required this.key,
    required this.title,
    required this.projectId,
    required this.projectName,
    this.detail,
    this.phaseId,
    this.contactId,
    this.stepId,
    this.dueDate,
    this.urgency = 0,
  });

  final NextStepSource source;
  final String kind;

  /// Stable id: the step id for stored steps, `kind:phaseId` for derived.
  final String key;
  final String title;

  /// Mono line under the title ("They missed the Sep 25 start.").
  final String? detail;
  final String projectId;
  final String projectName;
  final String? phaseId;
  final String? contactId;

  /// Set only for stored steps.
  final String? stepId;
  final DateTime? dueDate;

  /// Higher = more urgent; the cross-project card shows the highest.
  final int urgency;
}
