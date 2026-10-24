import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/features/projects/models/project_budget_item.dart';
import 'package:keystona/features/projects/presenters/contractor_presenter.dart';
import 'package:keystona/features/projects/presenters/note_presenter.dart';
import 'package:keystona/features/projects/presenters/projdoc_format.dart';
import 'package:keystona/features/projects/presenters/projdoc_presenter.dart';

import 'people_docs_harness.dart';

ProjectBudgetItem _item(String id, double cost, {String? receipt}) =>
    ProjectBudgetItem(
      id: id,
      projectId: pid,
      userId: 'user-1',
      name: id,
      category: 'materials',
      actualCost: cost,
      receiptDocumentId: receipt,
      createdAt: today,
      updatedAt: today,
    );

void main() {
  group('ProjdocFormat', () {
    test('money drops cents only when whole', () {
      expect(ProjdocFormat.money(1400), '\$1,400');
      expect(ProjdocFormat.money(86.41), '\$86.41');
    });
    test('parseMoney reads typed amounts', () {
      expect(ProjdocFormat.parseMoney('\$1,400.50'), 1400.5);
      expect(ProjdocFormat.parseMoney('abc'), isNull);
    });
    test('dates are tracked capitals', () {
      expect(ProjdocFormat.shortDate(DateTime(2026, 10, 4)), 'OCT 4');
      expect(ProjdocFormat.monthYear(DateTime(2027, 3, 1)), 'MAR 2027');
      expect(ProjdocFormat.range(DateTime(2026, 9, 28), DateTime(2026, 10, 23)),
          'SEP 28 – OCT 23');
    });
  });

  group('SiteDays', () {
    final monday = DateTime(2026, 10, 5);
    final friday = DateTime(2026, 10, 9);
    test('ranges and lists', () {
      expect(SiteDays.includes('Mon – Thu', monday), isTrue);
      expect(SiteDays.includes('Mon – Thu', friday), isFalse);
      expect(SiteDays.includes('Mon, Fri', friday), isTrue);
      expect(SiteDays.includes('Weekdays', friday), isTrue);
      expect(SiteDays.includes('Weekends', friday), isFalse);
      expect(SiteDays.includes(null, monday), isFalse);
      expect(SiteDays.includes('whenever', monday), isFalse);
    });
  });

  group('ContractorPresenter', () {
    test('title is the company, person is the contact name', () {
      final c = contractorRow('c', name: 'Mike Alvarez', company: "Mike's Tile");
      expect(ContractorPresenter.title(c), "Mike's Tile");
      expect(ContractorPresenter.person(c), 'Mike Alvarez');
      final solo = contractorRow('d', name: 'Dana', company: null);
      expect(ContractorPresenter.title(solo), 'Dana');
      expect(ContractorPresenter.person(solo), isNull);
    });

    test('money uses the contract amount and paid payments', () {
      final c = contractorRow('c', contract: 2800);
      final m = ContractorPresenter.money(c, [
        paymentRow('p1', 'c', paid: today),
        paymentRow('p2', 'c', label: 'Balance'),
        paymentRow('p3', 'other', paid: today),
      ]);
      expect(m.total, 2800);
      expect(m.paid, 1400);
      expect(m.fraction, 0.5);
      expect(m.paidInFull, isFalse);
    });

    test('without a contract the scheduled payments are the total', () {
      final c = contractorRow('c');
      final m = ContractorPresenter.money(c, [
        paymentRow('p1', 'c', paid: today, amount: 100),
        paymentRow('p2', 'c', amount: 100),
      ]);
      expect(m.total, 200);
      expect(m.paid, 100);
    });

    test('the next unpaid payment is the balance button target', () {
      final c = contractorRow('c');
      final sorted = ContractorPresenter.paymentsOf(c, [
        paymentRow('b', 'c', label: 'Balance', due: DateTime(2026, 10, 23)),
        paymentRow('a', 'c', paid: today, due: DateTime(2026, 9, 28)),
      ]);
      expect(sorted.first.id, 'a');
      expect(ContractorPresenter.nextUnpaid(sorted)?.id, 'b');
    });

    test('rating prompt picks a finished, unrated contractor', () {
      final phases = [phaseRow('ph', 'Plumbing', status: 'completed')];
      final rated = contractorRow('c1', phaseId: 'ph', rating: 5);
      final open = contractorRow('c2', phaseId: 'ph');
      expect(ContractorPresenter.ratingPrompt([rated, open], phases)?.id, 'c2');
      expect(
        ContractorPresenter.ratingPrompt([rated, open], phases, keep: 'c1')?.id,
        'c1',
      );
      expect(ContractorPresenter.ratingPrompt([rated], phases), isNull);
    });

    test('panel summary lists the names', () {
      expect(ContractorPresenter.panelSummary(const []), isNull);
      expect(
        ContractorPresenter.panelSummary([
          contractorRow('a', company: 'A Co'),
          contractorRow('b', company: 'B Co'),
        ]),
        '2 · A CO, B CO',
      );
    });
  });

  group('NotePresenter', () {
    test('split takes the first sentence as the title', () {
      final s = NotePresenter.split('Warm gray it is. Mike needs it Wednesday.');
      expect(s.title, 'Warm gray it is');
      expect(s.content, 'Mike needs it Wednesday.');
    });
    test('a short post is title and content both', () {
      final s = NotePresenter.split('Tile arrived');
      expect(s.title, 'Tile arrived');
      expect(s.content, 'Tile arrived');
    });
    test('counts and filters', () {
      final notes = [
        noteRow('a', kind: 'decided'),
        noteRow('b', kind: 'follow_up'),
        noteRow('c', kind: 'follow_up', followUpDone: today),
        noteRow('d'),
      ];
      expect(NotePresenter.decisions(notes), 1);
      expect(NotePresenter.openFollowUps(notes), 1);
      expect(
        NotePresenter.filtered(notes, NoteFilter.followUp, {}).length,
        2,
      );
      expect(
        NotePresenter.filtered(notes, NoteFilter.photos, {'d'}).single.id,
        'd',
      );
    });
    test('panel summary shows the count and the first note', () {
      expect(NotePresenter.panelSummary(const []), isNull);
      expect(
        NotePresenter.panelSummary([noteRow('a', title: 'Tile delivered')]),
        '1 · "TILE DELIVERED" · OCT 5',
      );
    });
  });

  group('ProjdocPresenter', () {
    test('coverage counts receipts against all spending', () {
      final c = ProjdocPresenter.coverage([
        _item('a', 1200, receipt: 'd1'),
        _item('b', 300),
      ]);
      expect(c.covered, 1200);
      expect(c.spent, 1500);
    });
    test('panel summary', () {
      expect(ProjdocPresenter.panelSummary(const []), isNull);
      expect(
        ProjdocPresenter.panelSummary([
          linkRow('1', 'a', 'receipt'),
          linkRow('2', 'b', 'receipt'),
          linkRow('3', 'c', 'permit'),
        ]),
        '3 · 2 RECEIPTS, 1 PERMIT',
      );
    });
    test('groups put permits and contracts apart from receipts', () {
      final links = [
        linkRow('1', 'a', 'receipt'),
        linkRow('2', 'b', 'contract'),
        linkRow('3', 'c', 'warranty'),
      ];
      expect(ProjdocPresenter.paperwork(links).single.id, '2');
      expect(ProjdocPresenter.receipts(links).single.id, '1');
      expect(ProjdocPresenter.others(links).single.id, '3');
    });
  });
}
