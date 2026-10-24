import 'package:flutter/widgets.dart';

import 'models/project_phase.dart';
import 'phases_rules.dart';
import 'services/project_plan_service.dart';

/// Field state and validation of PhaseEdit. Pure Dart apart from the text
/// controllers it owns; the screen only composes widgets around it.
class PhaseFormController extends ChangeNotifier {
  PhaseFormController({ProjectPhase? existing})
      : originalStatus = existing?.status ?? 'planning',
        status = existing?.status ?? 'planning',
        start = existing?.plannedStartDate,
        end = existing?.plannedEndDate {
    name.text = existing?.name ?? '';
    description.text = existing?.description ?? '';
    final plan = existing?.plannedBudget;
    budget.text = plan == null || plan <= 0
        ? ''
        : PhasesRules.money(plan).substring(1);
    for (final c in [name, description, budget]) {
      c.addListener(notifyListeners);
    }
  }

  /// The kit caps a name at 60 characters and the description at 300.
  static const int nameMax = 60;
  static const int descriptionMax = 300;

  final name = TextEditingController();
  final description = TextEditingController();
  final budget = TextEditingController();

  DateTime? start;
  DateTime? end;
  String status;

  /// Status the phase had when the form opened (drives the status machine).
  final String originalStatus;

  void setStart(DateTime value) {
    start = value;
    notifyListeners();
  }

  void setEnd(DateTime value) {
    end = value;
    notifyListeners();
  }

  void setStatus(String value) {
    status = value;
    notifyListeners();
  }

  bool get endsBeforeStart => ProjectPlanService.endsBeforeStart(start, end);

  /// Name filled in and the dates in order.
  bool get canSave => name.text.trim().isNotEmpty && !endsBeforeStart;

  double? get budgetAmount => PhasesRules.parseAmount(budget.text);

  @override
  void dispose() {
    name.dispose();
    description.dispose();
    budget.dispose();
    super.dispose();
  }
}
