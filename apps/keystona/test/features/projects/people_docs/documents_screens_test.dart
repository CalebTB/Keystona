import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/core/widgets/aurora/aurora_arch_refresh.dart';
import 'package:keystona/core/widgets/aurora/aurora_button.dart';
import 'package:keystona/core/widgets/aurora/aurora_chip.dart';
import 'package:keystona/core/widgets/aurora/aurora_glide_group.dart';
import 'package:keystona/features/projects/models/project_budget_item.dart';
import 'package:keystona/features/projects/models/project_document_link.dart';
import 'package:keystona/features/projects/project_documents_copy.dart';
import 'package:keystona/features/projects/screens/project_documents_screen.dart';
import 'package:keystona/features/projects/screens/project_link_docs_screen.dart';
import 'package:keystona/features/projects/widgets/projdoc_skeleton.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../support/fake_projects_repositories.dart';
import 'people_docs_harness.dart';

ProjectBudgetItem _item(String id, String name, double cost, String docId) =>
    ProjectBudgetItem(
      id: id,
      projectId: pid,
      userId: 'user-1',
      name: name,
      category: 'fixtures',
      actualCost: cost,
      isPaid: true,
      receiptDocumentId: docId,
      purchasedOn: DateTime(2026, 10, 1),
      createdAt: today,
      updatedAt: today,
    );

PeopleDocsFakes _fakes({bool empty = false}) {
  return PeopleDocsFakes(
    documents: FakeProjectDocumentsRepository(
      links: empty
          ? []
          : [
              linkRow('l1', 'd1', 'receipt', at: DateTime(2026, 10, 1)),
              linkRow(
                'l2',
                'd2',
                'receipt',
                name: 'Ace Supply',
                at: DateTime(2026, 9, 22),
              ),
              linkRow(
                'l3',
                'd3',
                'permit',
                name: 'Bath renovation permit',
                at: DateTime(2026, 8, 28),
              ),
            ],
      documents: [
        ProjectDocumentCandidate(
          id: 'd1',
          name: 'Brightway Home receipt',
          typeName: 'Receipt',
          createdAt: DateTime(2026, 10, 1),
        ),
        ProjectDocumentCandidate(
          id: 'd4',
          name: "Mike's Tile & Bath contract",
          typeName: 'Contract',
          createdAt: DateTime(2026, 8, 28),
        ),
        ProjectDocumentCandidate(
          id: 'd5',
          name: 'Ace Supply receipt',
          typeName: 'Receipt',
          createdAt: DateTime(2026, 9, 30),
        ),
        ProjectDocumentCandidate(
          id: 'd6',
          name: 'Vanity faucet warranty',
          typeName: 'Warranty',
          createdAt: DateTime(2026, 9, 1),
        ),
      ],
      missing: const [
        MissingPaperwork(
          kind: 'receipt',
          title: 'Shower trim kit',
          detail: 'Ace Supply',
          itemId: 'i9',
          amount: 86.41,
        ),
        MissingPaperwork(
          kind: 'contract',
          title: "Contract with Mike's Tile & Bath",
          projectContractorId: 'c1',
        ),
      ],
    ),
    budget: FakeProjectBudgetRepository(
      items: [
        _item('i1', 'Vanity + toilet', 1200, 'd1'),
        _item('i2', 'Backer board', 330, 'd2'),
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

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('ProjectDocumentsScreen', () {
    testPeopleResponsive(
      'project documents',
      () => const ProjectDocumentsScreen(projectId: pid),
      wrap: peopleDocsScope(_fakes()),
    );

    testWidgets('pull to refresh is the arch', (t) async {
      await openScreen(
        t,
        const ProjectDocumentsScreen(projectId: pid),
        _fakes(),
      );
      expect(
        find.byType(AuroraArchRefresh, skipOffstage: false),
        findsOneWidget,
      );
    });

    testWidgets('counts, missing card and groups', (t) async {
      await openScreen(
        t,
        const ProjectDocumentsScreen(projectId: pid),
        _fakes(),
      );
      expect(
        find.text('3 LINKED · 2 RECEIPTS · 1 PERMIT · 0 CONTRACTS'),
        findsOneWidget,
      );
      expect(find.text('MISSING · 2'), findsOneWidget);
      expect(
        find.text('1 purchase has no receipt, and no contract yet'),
        findsOneWidget,
      );
      expect(find.text('PERMITS & CONTRACTS · 1'), findsOneWidget);
      expect(find.text('RECEIPTS · 2'), findsOneWidget);
      expect(find.text('\$1,530 OF \$1,530 SPENT'), findsOneWidget);
    });

    testWidgets('positions: Link at the right, amounts at the right edge', (
      t,
    ) async {
      await openScreen(
        t,
        const ProjectDocumentsScreen(projectId: pid),
        _fakes(),
      );
      final w = t.getSize(find.byType(ProjectDocumentsScreen)).width;
      expect(
        t.getRect(find.text(ProjectDocumentsCopy.link)).right,
        greaterThan(w - 60),
      );
      expect(t.getRect(find.text('\$1,200')).right, greaterThan(w - 40));
      expect(t.getTopLeft(find.text('Brightway Home')).dx, lessThan(w / 3));
    });

    testWidgets('filter chips show counts and narrow the list', (t) async {
      await openScreen(
        t,
        const ProjectDocumentsScreen(projectId: pid),
        _fakes(),
      );
      expect(find.byType(FilterPillFace), findsNWidgets(4));
      await t.tap(find.text(ProjectDocumentsCopy.filterPermits));
      await t.pumpAndSettle();
      // C9: rows that do not match stay built but hidden (no taps, no space).
      expect(find.text('Brightway Home').hitTestable(), findsNothing);
      expect(find.text('Bath renovation permit').hitTestable(), findsOneWidget);
    });

    testWidgets('the missing card collapses', (t) async {
      await openScreen(
        t,
        const ProjectDocumentsScreen(projectId: pid),
        _fakes(),
      );
      expect(find.text('Shower trim kit'), findsOneWidget);
      await t.tap(find.text('MISSING · 2'));
      await t.pumpAndSettle();
      expect(find.text('Shower trim kit'), findsNothing);
    });

    testWidgets('removing a link can be undone', (t) async {
      final fakes = _fakes();
      await openScreen(t, const ProjectDocumentsScreen(projectId: pid), fakes);
      await _tapVisible(t, find.text('Ace Supply'));
      await t.tap(find.text(ProjectDocumentsCopy.unlink));
      await t.pumpAndSettle();
      expect(fakes.documents.links.any((l) => l.id == 'l2'), isFalse);
      await t.tap(
        find.descendant(of: find.byType(SnackBar), matching: find.text('Undo')),
      );
      await t.pumpAndSettle();
      expect(fakes.documents.links.any((l) => l.id == 'l2'), isTrue);
    });

    testWidgets('empty state offers Link documents', (t) async {
      await openScreen(
        t,
        const ProjectDocumentsScreen(projectId: pid),
        _fakes(empty: true),
      );
      expect(find.text(ProjectDocumentsCopy.emptyTitle), findsOneWidget);
    });

    testWidgets('error shows the retry view', (t) async {
      final fakes = _fakes()..documents.failWith = Exception('boom');
      await openScreen(t, const ProjectDocumentsScreen(projectId: pid), fakes);
      expect(find.text(ProjectDocumentsCopy.loadError), findsOneWidget);
    });

    testWidgets('loading shows the skeleton', (t) async {
      await pumpLoadingFrame(
        t,
        const ProjectDocumentsScreen(projectId: pid),
        _fakes(),
      );
      expect(find.byType(ProjdocSkeleton), findsOneWidget);
      await t.pumpAndSettle();
    });
  });

  group('ProjectLinkDocsScreen', () {
    testPeopleResponsive(
      'link documents',
      () => const ProjectLinkDocsScreen(projectId: pid),
      wrap: peopleDocsScope(_fakes()),
    );

    testWidgets(
      'already linked documents are locked; the CTA starts disabled',
      (t) async {
        await openScreen(
          t,
          const ProjectLinkDocsScreen(projectId: pid),
          _fakes(),
        );
        expect(
          find.text(ProjectDocumentsCopy.alreadyOnProject),
          findsOneWidget,
        );
        expect(find.text(ProjectDocumentsCopy.ctaNone), findsOneWidget);
        expect(find.text(ProjectDocumentsCopy.scanNew), findsOneWidget);
      },
    );

    testWidgets('picking two documents links them with their guessed types', (
      t,
    ) async {
      final fakes = _fakes();
      await openScreenInRouter(
        t,
        const ProjectLinkDocsScreen(projectId: pid),
        fakes,
      );
      await _tapVisible(t, find.text("Mike's Tile & Bath contract"));
      await _tapVisible(t, find.text('Ace Supply receipt'));
      expect(find.text(ProjectDocumentsCopy.cta(2)), findsOneWidget);
      await _tapVisible(t, find.text(ProjectDocumentsCopy.cta(2)));
      final linked = {
        for (final l in fakes.documents.links) l.documentId: l.linkType,
      };
      expect(linked['d4'], 'contract');
      expect(linked['d5'], 'receipt');
    });

    testWidgets('the chip pill glides to the tapped option (C13)', (t) async {
      await openScreen(
        t,
        const ProjectLinkDocsScreen(projectId: pid),
        _fakes(),
      );
      final group = find.byWidgetPredicate((w) => w is AuroraGlideGroup);
      final from = t.getCenter(find.text(ProjectDocumentsCopy.chipAll));
      final target = find.text(ProjectDocumentsCopy.chipReceipts);
      final to = t.getCenter(target);
      expect(to.dy, closeTo(from.dy, 1), reason: 'same line');

      await t.tap(target);
      await t.pump();
      await t.pump(const Duration(milliseconds: 100));
      final mid = debugGlidePills(t.renderObject(group));
      expect(mid, hasLength(1));
      final x = t.getTopLeft(group).dx + mid.single.center.dx;
      expect(x, greaterThan(from.dx));
      expect(x, lessThan(to.dx));

      await t.pumpAndSettle();
      final end = debugGlidePills(t.renderObject(group));
      expect(t.getTopLeft(group).dx + end.single.center.dx, closeTo(to.dx, 1));
    });

    testWidgets('chips and search narrow the list', (t) async {
      await openScreen(
        t,
        const ProjectLinkDocsScreen(projectId: pid),
        _fakes(),
      );
      await t.tap(find.text(ProjectDocumentsCopy.chipWarranties));
      await t.pumpAndSettle();
      // C9: rows that do not match stay built but hidden.
      expect(find.text('Vanity faucet warranty').hitTestable(), findsOneWidget);
      expect(find.text('Ace Supply receipt').hitTestable(), findsNothing);
      await t.tap(find.text(ProjectDocumentsCopy.chipAll));
      await t.pumpAndSettle();
      await t.enterText(find.byType(TextField).first, 'faucet');
      await t.pumpAndSettle();
      expect(find.text('Ace Supply receipt').hitTestable(), findsNothing);
      expect(find.text('Vanity faucet warranty').hitTestable(), findsOneWidget);
    });

    testWidgets(
      'positions: Cancel at the left, Done at the right, CTA full width',
      (t) async {
        await openScreen(
          t,
          const ProjectLinkDocsScreen(projectId: pid),
          _fakes(),
        );
        final w = t.getSize(find.byType(ProjectLinkDocsScreen)).width;
        expect(
          t.getTopLeft(find.text(ProjectDocumentsCopy.cancel)).dx,
          lessThan(w / 4),
        );
        expect(
          t.getRect(find.text(ProjectDocumentsCopy.done)).right,
          greaterThan(w - 60),
        );
        await t.ensureVisible(find.text(ProjectDocumentsCopy.ctaNone));
        expect(
          t.getRect(find.text(ProjectDocumentsCopy.ctaNone)).center.dx,
          closeTo(w / 2, 2),
        );
      },
    );

    testWidgets('the bottom CTA plays the full save too, like Done', (t) async {
      final fakes = _fakes();
      await openScreenInRouter(
        t,
        const ProjectLinkDocsScreen(projectId: pid),
        fakes,
      );
      await _tapVisible(t, find.text("Mike's Tile & Bath contract"));
      final cta = find.widgetWithText(SaveButton, ProjectDocumentsCopy.cta(1));
      expect(cta, findsOneWidget);
      await t.ensureVisible(cta);
      await t.pumpAndSettle();
      await t.tap(cta);
      await t.pump();
      await t.pump(const Duration(milliseconds: 50));
      final buttons = t.widgetList<SaveButton>(find.byType(SaveButton));
      expect(buttons, hasLength(2), reason: 'header Done and bottom CTA');
      for (final b in buttons) {
        expect(b.status, isNot(SaveStatus.idle));
      }
      expect(
        find.byType(ProjectLinkDocsScreen),
        findsOneWidget,
        reason: 'still open while the save plays',
      );
      await t.pumpAndSettle();
      expect(
        find.text(ProjectDocumentsCopy.linkedSnack(1)),
        findsOneWidget,
        reason: 'onDone runs after the save has played',
      );
    });
  });
}
