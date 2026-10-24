import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/features/projects/models/project_budget_summary.dart';
import 'package:keystona/features/projects/models/project_overview.dart';
import 'package:keystona/features/projects/presenters/project_card_view.dart';
import 'package:keystona/features/projects/presenters/project_form_values.dart';
import 'package:keystona/features/projects/presenters/project_money.dart';
import 'package:keystona/features/projects/presenters/projects_list_view.dart';
import 'package:keystona/features/projects/services/project_status_service.dart';

import 'projects_shell_harness.dart';

ProjectBudgetSummary _summary({
  double spent = 8420,
  double total = 14500,
  List<CategoryBudgetLine> categories = const [],
}) =>
    ProjectBudgetSummary(
      total: total,
      spent: spent,
      notPaid: 0,
      categories: categories,
      itemCount: 0,
    );

void main() {
  group('ProjectMoney', () {
    test('whole dollars with separators', () {
      expect(ProjectMoney.whole(1100), '\$1,100');
      expect(ProjectMoney.whole(25220), '\$25,220');
      expect(ProjectMoney.whole(0), '\$0');
    });

    test('parses what people type', () {
      expect(ProjectMoney.parse('\$6,500'), 6500);
      expect(ProjectMoney.parse(''), isNull);
      expect(ProjectMoney.isValidAmount('abc'), isFalse);
      expect(ProjectMoney.isValidAmount(''), isTrue);
    });
  });

  group('BudgetLineView', () {
    test('under 80% is cobalt and says what the total is', () {
      final v = BudgetLineView.from(spent: 710, total: 1000);
      expect(v.tone, StatusTone.cobalt);
      expect(v.text, 'OF \$1,000');
    });

    test('80-100% is amber and says what is left', () {
      final v = BudgetLineView.from(spent: 1840, total: 2000);
      expect(v.tone, StatusTone.amber);
      expect(v.text, '\$160 LEFT');
    });

    test('over is coral and says how much', () {
      final v = BudgetLineView.from(spent: 1620, total: 1000);
      expect(v.tone, StatusTone.coral);
      expect(v.text, '\$620 OVER');
    });

    test('a category over its plan gets a chip', () {
      final v = BudgetLineView.from(
        spent: 8420,
        total: 14500,
        budget: _summary(categories: const [
          CategoryBudgetLine(
            category: 'fixtures',
            planned: 1000,
            spent: 1620,
            notPaid: 0,
            itemCount: 3,
          ),
        ]),
      );
      expect(v.overChip, 'FIXTURES OVER');
      expect(v.text, isNull);
    });

    test('no total: spent only, no bar', () {
      final v = BudgetLineView.from(spent: 300, total: 0);
      expect(v.fraction, isNull);
      expect(v.text, 'SPENT');
    });
  });

  group('ProjectsListView', () {
    test('groups by status and sorts the ones needing a look first', () {
      final repos = busyRepos();
      final overviews = [
        for (final p in repos.projects.projects)
          ProjectOverview(
            project: p,
            phases: repos.projects.phases[p.id] ?? const [],
          ),
      ];
      final view = ProjectsListView.build(overviews, today: today());
      expect(view.inProgress.map((c) => c.name),
          ['Fence replacement', 'Kitchen backsplash']);
      expect(view.later.map((r) => r.pill), ['PLANNING', 'ON HOLD']);
      expect(view.finishedCount, 1);
      expect(view.counts.inProgress, 2);
      expect(view.counts.behind, 1);
    });

    test('search shows at five projects and filters by name', () {
      final repos = busyRepos();
      final overviews = [
        for (final p in repos.projects.projects) ProjectOverview(project: p),
      ];
      expect(ProjectsListView.build(overviews, today: today()).showSearch, isTrue);
      final view = ProjectsListView.build(overviews, today: today(), query: 'deck');
      expect(view.matchCount, 1);
    });

    test('a cancelled project is left out', () {
      final overviews = [
        ProjectOverview(project: project('x', status: 'cancelled')),
      ];
      expect(ProjectsListView.build(overviews, today: today()).hasAny, isFalse);
    });
  });

  group('ProjectFormValues', () {
    test('needs a name; end before start blocks saving', () {
      const empty = ProjectFormValues();
      expect(empty.canSave, isFalse);
      final named = empty.copyWith(name: 'Hall bath');
      expect(named.canSave, isTrue);
      final bad = named.copyWith(
        start: DateTime(2026, 12, 11),
        end: DateTime(2026, 11, 2),
      );
      expect(bad.datesValid, isFalse);
      expect(bad.canSave, isFalse);
      expect(bad.durationLabel, isNull);
    });

    test('duration under the finish field', () {
      final v = const ProjectFormValues(name: 'x').copyWith(
        start: DateTime(2026, 11, 2),
        end: DateTime(2026, 12, 11),
      );
      expect(v.durationLabel, '6 WEEKS');
    });

    test('a non-numeric budget is invalid', () {
      final v = const ProjectFormValues(name: 'x').copyWith(budgetText: 'lots');
      expect(v.budgetValid, isFalse);
      expect(v.canSave, isFalse);
    });

    test('phase amounts add up to the plan amount', () {
      final v = const ProjectFormValues(name: 'x').copyWith(budgetText: '6500');
      final sum = v.phaseRows
          .map((r) => ProjectMoney.parse(r.amount)!)
          .fold<double>(0, (a, b) => a + b);
      expect(sum, 5850);
      expect(v.phaseDrafts, hasLength(5));
    });

    test('no budget: no amounts', () {
      const v = ProjectFormValues(name: 'x');
      expect(v.phaseRows.every((r) => r.amount.isEmpty), isTrue);
    });

    test('a type tile sets the kind and the type', () {
      final v = ProjectFormValues.fromType('deck_build');
      expect(v.kind, 'outdoor');
      expect(v.typeToSave, 'deck_build');
      expect(const ProjectFormValues().typeToSave, 'general_renovation');
    });
  });
}
