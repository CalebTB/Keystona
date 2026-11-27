import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:keystona/core/theme/aurora_colors.dart';
import 'package:keystona/core/widgets/aurora/aurora_row_transition.dart';
import 'package:keystona/core/widgets/aurora/aurora_shake.dart';
import 'package:keystona/core/widgets/error_view.dart';
import 'package:keystona/features/projects/contractors_copy.dart';
import 'package:keystona/features/projects/models/project_budget_item.dart';
import 'package:keystona/features/projects/project_people_routes.dart';
import 'package:keystona/features/projects/screens/contractor_detail_screen.dart';
import 'package:keystona/features/projects/screens/project_contractors_screen.dart';
import 'package:keystona/features/projects/widgets/contractor_skeleton.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../support/fake_projects_repositories.dart';
import '../../../support/responsive_harness.dart';
import 'people_docs_harness.dart';

PeopleDocsFakes _fakes({bool withContractors = true}) {
  return PeopleDocsFakes(
    contractors: FakeProjectContractorsRepository(
      contractors: withContractors
          ? [
              contractorRow(
                'c1',
                contactId: 'mt',
                name: 'Mike Alvarez',
                company: "Mike's Tile & Bath",
                role: 'install',
                phaseId: 'ph3',
                contract: 2800,
                foundVia: 'Neighbor referral',
              ),
              contractorRow(
                'c2',
                contactId: 'jr',
                phaseId: 'ph2',
                contract: 1600,
              ),
            ]
          : [],
      payments: [
        paymentRow(
          'p1',
          'c1',
          label: 'Deposit',
          due: DateTime(2026, 9, 28),
          paid: DateTime(2026, 9, 28),
        ),
        paymentRow('p2', 'c1', label: 'Balance', due: DateTime(2026, 10, 23)),
        paymentRow(
          'p3',
          'c2',
          label: 'Paid in full',
          amount: 1600,
          paid: DateTime(2026, 9, 19),
        ),
      ],
    ),
    phases: FakeProjectPhasesRepository(
      phases: [
        phaseRow('ph2', 'Plumbing rough-in', status: 'completed', order: 1),
        phaseRow(
          'ph3',
          'Tile & fixtures',
          status: 'in_progress',
          order: 2,
          start: DateTime(2026, 9, 28),
          end: DateTime(2026, 10, 23),
        ),
      ],
    ),
  );
}

Future<void> _tapVisible(WidgetTester t, Finder f) async {
  await t.ensureVisible(f);
  await t.pumpAndSettle();
  await t.tap(f);
  await t.pumpAndSettle();
}

/// The detail screen inside a router (it leaves through `context.go`).
Future<void> _openDetailInRouter(WidgetTester t, PeopleDocsFakes fakes) async {
  t.view.physicalSize = kViewports[1].size;
  t.view.devicePixelRatio = 1.0;
  addTearDown(t.view.reset);
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) =>
            const ContractorDetailScreen(projectId: pid, contractorId: 'c1'),
      ),
      GoRoute(
        path: ProjectPeopleRoutes.contractors(pid),
        builder: (_, _) => const Scaffold(body: Text('contractors list')),
      ),
    ],
  );
  addTearDown(router.dispose);
  await t.pumpWidget(
    peopleDocsScope(fakes)(MaterialApp.router(routerConfig: router)),
  );
  await t.pumpAndSettle();
}

/// Horizontal offset of the first [AuroraShake] (non-zero mid-shake, A6).
double _shakeDx(WidgetTester t) => t
    .widget<Transform>(
      find
          .descendant(
            of: find.byType(AuroraShake).first,
            matching: find.byType(Transform),
          )
          .first,
    )
    .transform
    .getTranslation()
    .x;

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('ProjectContractorsScreen', () {
    testPeopleResponsive(
      'contractors list',
      () => const ProjectContractorsScreen(projectId: pid),
      wrap: peopleDocsScope(_fakes()),
    );

    testWidgets('header totals and money lines', (t) async {
      await openScreen(
        t,
        const ProjectContractorsScreen(projectId: pid),
        _fakes(),
      );
      expect(
        find.text('2 ON THIS JOB · \$4,400 CONTRACTED · \$3,000 PAID'),
        findsOneWidget,
      );
      expect(find.text('\$1,400 of \$2,800 paid'), findsOneWidget);
      expect(find.text('\$1,600 · paid in full'), findsOneWidget);
      expect(
        find.text(ContractorsCopy.pinnedInEmergency.toUpperCase()),
        findsNothing,
      );
    });

    testWidgets('positions: + Add at the right, back label at the left', (
      t,
    ) async {
      await openScreen(
        t,
        const ProjectContractorsScreen(projectId: pid),
        _fakes(),
      );
      final w = t.getSize(find.byType(ProjectContractorsScreen)).width;
      expect(
        t.getRect(find.text(ContractorsCopy.add)).right,
        greaterThan(w - 40),
      );
      expect(
        t.getTopLeft(find.text('Primary bath renovation').first).dx,
        lessThan(w / 3),
      );
      final mike = t.getRect(find.text("Mike's Tile & Bath"));
      final jr = t.getRect(find.text('J&R Plumbing'));
      expect(mike.top, lessThan(jr.top));
      expect(mike.left, closeTo(jr.left, 1));
    });

    testWidgets('a finished phase asks for a rating and saves the stars', (
      t,
    ) async {
      final handle = t.ensureSemantics();
      final fakes = _fakes();
      await openScreen(
        t,
        const ProjectContractorsScreen(projectId: pid),
        fakes,
      );
      expect(
        find.text('How did J&R Plumbing do on the plumbing rough-in?'),
        findsOneWidget,
      );
      await t.tap(find.bySemanticsLabel(ContractorsCopy.starLabel(4)));
      await t.pumpAndSettle();
      expect(fakes.contractors.contractors.last.rating, 4);
      expect(find.text(ContractorsCopy.rateNoteAfter(4)), findsOneWidget);
      handle.dispose();
    });

    testWidgets('offline: a rating is refused with a snackbar', (t) async {
      final handle = t.ensureSemantics();
      final fakes = _fakes();
      await openScreen(
        t,
        const ProjectContractorsScreen(projectId: pid),
        fakes,
        online: false,
      );
      await t.tap(find.bySemanticsLabel(ContractorsCopy.starLabel(5)));
      await t.pumpAndSettle();
      expect(find.text(ContractorsCopy.needsConnection), findsOneWidget);
      expect(fakes.contractors.contractors.last.rating, isNull);
      handle.dispose();
    });

    testWidgets('empty state offers to add a contractor', (t) async {
      await openScreen(
        t,
        const ProjectContractorsScreen(projectId: pid),
        _fakes(withContractors: false),
      );
      expect(find.text(ContractorsCopy.emptyTitle), findsOneWidget);
      expect(find.text(ContractorsCopy.emptyAction), findsOneWidget);
    });

    testWidgets('a linked contractor grows in and flashes after the sheet '
        'closes, not under it', (t) async {
      final fakes = _fakes();
      await openScreen(
        t,
        const ProjectContractorsScreen(projectId: pid),
        fakes,
      );
      expect(find.byType(AuroraRowEnterOnce), findsNWidgets(2));
      await t.tap(find.text(ContractorsCopy.add));
      await t.pumpAndSettle();
      await t.tap(find.text('Summit Heating'));
      await t.pumpAndSettle();

      // Linked, details sheet open: the new row waits, nothing plays under it.
      expect(fakes.contractors.contractors, hasLength(3));
      expect(find.text(ContractorsCopy.editTitle), findsOneWidget);
      expect(find.byType(AuroraRowEnterOnce), findsNWidgets(2));

      await t.tap(find.text(ContractorsCopy.cancel));
      await t.pump();
      await t.pump(const Duration(milliseconds: 50));

      // Sheet closed: the new row has mounted active, and it is still growing.
      final rows = t.widgetList<AuroraRowEnterOnce>(
        find.byType(AuroraRowEnterOnce),
      );
      expect(rows, hasLength(3));
      expect(rows.where((r) => r.active), hasLength(1));
      final grow = t.widget<SizeTransition>(
        find
            .descendant(
              of: find.byWidgetPredicate(
                (w) => w is AuroraRowEnterOnce && w.active,
              ),
              matching: find.byType(SizeTransition),
            )
            .first,
      );
      expect(grow.sizeFactor.value, lessThan(1));

      // Once grown, the lime flash runs, then it settles.
      await t.pump(const Duration(milliseconds: 400));
      final lime = find.descendant(
        of: find.byWidgetPredicate((w) => w is AuroraRowEnterOnce && w.active),
        matching: find.byWidgetPredicate(
          (w) =>
              w is DecoratedBox &&
              w.decoration is BoxDecoration &&
              (w.decoration as BoxDecoration).color == AuroraColors.lime,
        ),
      );
      final fade = t.widget<FadeTransition>(
        find.ancestor(of: lime, matching: find.byType(FadeTransition)).first,
      );
      expect(fade.opacity.value, greaterThan(0));
      await t.pumpAndSettle();
    });

    testWidgets('error shows retry', (t) async {
      final fakes = _fakes()..contractors.failWith = Exception('boom');
      await openScreen(
        t,
        const ProjectContractorsScreen(projectId: pid),
        fakes,
      );
      expect(find.byType(ErrorView), findsOneWidget);
      expect(find.text(ContractorsCopy.loadError), findsOneWidget);
    });

    testWidgets('loading shows the skeleton', (t) async {
      await pumpLoadingFrame(
        t,
        const ProjectContractorsScreen(projectId: pid),
        _fakes(),
      );
      expect(find.byType(ContractorSkeleton), findsOneWidget);
      await t.pumpAndSettle();
    });
  });

  group('ContractorDetailScreen', () {
    testPeopleResponsive(
      'contractor detail',
      () => const ContractorDetailScreen(projectId: pid, contractorId: 'c1'),
      wrap: peopleDocsScope(_fakes()),
    );

    testWidgets('positions: Edit right, back left, actions in a row', (
      t,
    ) async {
      await openScreen(
        t,
        const ContractorDetailScreen(projectId: pid, contractorId: 'c1'),
        _fakes(),
      );
      final w = t.getSize(find.byType(ContractorDetailScreen)).width;
      expect(
        t.getRect(find.text(ContractorsCopy.edit)).right,
        greaterThan(w - 40),
      );
      expect(t.getTopLeft(find.text(ContractorsCopy.back)).dx, lessThan(w / 3));
      final call = t.getRect(find.text(ContractorsCopy.call));
      final text = t.getRect(find.text(ContractorsCopy.text));
      final email = t.getRect(find.text(ContractorsCopy.email));
      expect(call.center.dx, lessThan(text.center.dx));
      expect(text.center.dx, lessThan(email.center.dx));
      expect(call.center.dy, closeTo(text.center.dy, 1));
    });

    testWidgets('payments: deposit paid, balance due, buttons side by side', (
      t,
    ) async {
      await openScreen(
        t,
        const ContractorDetailScreen(projectId: pid, contractorId: 'c1'),
        _fakes(),
      );
      expect(find.text('of \$2,800 paid'), findsOneWidget);
      expect(find.text('PAID SEP 28'), findsOneWidget);
      expect(find.text('DUE OCT 23'), findsOneWidget);
      expect(
        find.text(ContractorsCopy.noReceipt.toUpperCase()),
        findsOneWidget,
      );
      final mark = t.getRect(find.text('Mark balance paid'));
      final other = t.getRect(find.text(ContractorsCopy.otherPayment));
      expect(mark.left, lessThan(other.left));
      expect(mark.center.dy, closeTo(other.center.dy, 1));
    });

    testWidgets('Mark balance paid stores today, then Undo clears it', (
      t,
    ) async {
      final fakes = _fakes();
      await openScreen(
        t,
        const ContractorDetailScreen(projectId: pid, contractorId: 'c1'),
        fakes,
      );
      await _tapVisible(t, find.text('Mark balance paid'));
      final balance = fakes.contractors.payments.firstWhere(
        (p) => p.id == 'p2',
      );
      expect(balance.paidOn, isNotNull);
      expect(find.text(ContractorsCopy.undo), findsOneWidget);
      await _tapVisible(t, find.text(ContractorsCopy.undo));
      expect(
        fakes.contractors.payments.firstWhere((p) => p.id == 'p2').paidOn,
        isNull,
      );
      expect(find.text('Mark balance paid'), findsOneWidget);
    });

    testWidgets('offline: marking paid is refused', (t) async {
      final fakes = _fakes();
      await openScreen(
        t,
        const ContractorDetailScreen(projectId: pid, contractorId: 'c1'),
        fakes,
        online: false,
      );
      await _tapVisible(t, find.text('Mark balance paid'));
      expect(find.text(ContractorsCopy.needsConnection), findsOneWidget);
      expect(
        fakes.contractors.payments.firstWhere((p) => p.id == 'p2').paidOn,
        isNull,
      );
    });

    testWidgets(
      'Other payment adds a labor expense with the contractor as vendor',
      (t) async {
        final fakes = _fakes();
        await openScreen(
          t,
          const ContractorDetailScreen(projectId: pid, contractorId: 'c1'),
          fakes,
        );
        await _tapVisible(t, find.text(ContractorsCopy.otherPayment));
        await t.enterText(find.byType(TextField).at(1), '250');
        await t.pumpAndSettle();
        await t.tap(find.text(ContractorsCopy.save));
        await t.pumpAndSettle();
        final item = fakes.budget.itemRows.single;
        expect(item.category, 'labor');
        expect(item.vendor, "Mike's Tile & Bath");
        expect(item.amount, 250);
        // Not a contract payment: the payment list is untouched.
        expect(fakes.contractors.payments.length, 3);
      },
    );

    testWidgets('editing a payment and deleting it can be undone', (t) async {
      final fakes = _fakes();
      await openScreen(
        t,
        const ContractorDetailScreen(projectId: pid, contractorId: 'c1'),
        fakes,
      );
      await _tapVisible(t, find.text('Balance'));
      expect(find.text(ContractorsCopy.paymentTitleEdit), findsOneWidget);
      await _tapVisible(t, find.text(ContractorsCopy.paymentDelete));
      expect(fakes.contractors.payments.any((p) => p.id == 'p2'), isFalse);
      await t.tap(
        find.descendant(
          of: find.byType(SnackBar),
          matching: find.text(ContractorsCopy.undo),
        ),
      );
      await t.pumpAndSettle();
      expect(fakes.contractors.payments.any((p) => p.id == 'p2'), isTrue);
    });

    testWidgets(
      'Save with the payment label cleared shakes it, saves nothing',
      (t) async {
        final fakes = _fakes();
        await openScreen(
          t,
          const ContractorDetailScreen(projectId: pid, contractorId: 'c1'),
          fakes,
        );
        await _tapVisible(t, find.text('Balance'));
        await t.enterText(find.widgetWithText(TextField, 'Balance'), '');
        await t.pump();
        await t.tap(find.text(ContractorsCopy.save));
        await t.pump();
        await t.pump(const Duration(milliseconds: 50));
        expect(_shakeDx(t), isNot(0));
        await t.pumpAndSettle();
        expect(
          find.text(ContractorsCopy.addWhat.toUpperCase()),
          findsOneWidget,
        );
        expect(
          fakes.contractors.payments.firstWhere((p) => p.id == 'p2').label,
          'Balance',
        );
      },
    );

    testWidgets('Edit saves the role', (t) async {
      final fakes = _fakes();
      await openScreen(
        t,
        const ContractorDetailScreen(projectId: pid, contractorId: 'c1'),
        fakes,
      );
      await t.tap(find.text(ContractorsCopy.edit));
      await t.pumpAndSettle();
      await t.enterText(find.byType(TextField).first, 'demo and install');
      await t.tap(find.text(ContractorsCopy.save));
      await t.pumpAndSettle();
      expect(
        fakes.contractors.contractors.firstWhere((c) => c.id == 'c1').role,
        'demo and install',
      );
    });

    testWidgets('Remove leaves, shows Undo and Undo puts it back', (t) async {
      final fakes = _fakes();
      await _openDetailInRouter(t, fakes);
      await _tapVisible(t, find.text(ContractorsCopy.remove));
      expect(fakes.contractors.contractors.any((c) => c.id == 'c1'), isFalse);
      expect(find.text('contractors list'), findsOneWidget);
      await t.tap(
        find.descendant(
          of: find.byType(SnackBar),
          matching: find.text(ContractorsCopy.undo),
        ),
      );
      await t.pumpAndSettle();
      expect(fakes.contractors.contractors.any((c) => c.id == 'c1'), isTrue);
      expect(
        fakes.contractors.payments.where((p) => p.projectContractorId == 'c1'),
        hasLength(2),
      );
    });

    testWidgets('an unknown contractor shows not found', (t) async {
      await openScreen(
        t,
        const ContractorDetailScreen(projectId: pid, contractorId: 'nope'),
        _fakes(),
      );
      expect(find.text(ContractorsCopy.notFoundTitle), findsOneWidget);
    });
  });
}
