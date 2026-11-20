import 'package:flutter_test/flutter_test.dart';
import 'package:keystona/features/projects/models/project_budget_item.dart';
import 'package:keystona/features/projects/models/project_trip.dart';
import 'package:keystona/features/projects/services/missing_contracts_service.dart';
import 'package:keystona/features/projects/services/project_budget_service.dart';

ProjectBudgetItem _item(String id, String? receipt) => ProjectBudgetItem(
  id: id,
  projectId: 'p1',
  userId: 'u1',
  name: 'Tile $id',
  category: 'fixtures',
  actualCost: 100,
  isPaid: true,
  receiptDocumentId: receipt,
  purchasedOn: DateTime(2026, 10, 1),
  createdAt: DateTime(2026, 10, 1),
  updatedAt: DateTime(2026, 10, 1),
);

void main() {
  group('receipts of deleted documents', () {
    final items = [_item('i1', 'live'), _item('i2', 'gone')];

    test('a deleted receipt counts as missing', () {
      final missing = ProjectBudgetService.missingReceipts(
        items,
        const <ProjectTrip>[],
        liveDocumentIds: {'live'},
      );
      expect(missing.map((m) => m.itemId), ['i2']);
    });

    test('without the live set every id is trusted', () {
      expect(ProjectBudgetService.missingReceipts(items, const []), isEmpty);
    });
  });

  group('contracts of deleted documents', () {
    final contractors = [
      {
        'id': 'pc1',
        'contact_id': 'c1',
        'linked_document_id': 'doc-live',
        'emergency_contacts': {'name': 'Mike', 'company_name': 'Mikes Tile'},
      },
      {
        'id': 'pc2',
        'contact_id': 'c2',
        'linked_document_id': 'doc-gone',
        'emergency_contacts': {'name': 'Ana', 'company_name': null},
      },
    ];

    test('a deleted linked contract counts as missing', () {
      final missing = MissingContractsService.find(
        contractors: contractors,
        contractLinks: const [],
        liveDocumentIds: {'doc-live'},
      );
      expect(missing.map((m) => m.projectContractorId), ['pc2']);
      expect(missing.single.title, 'Contract with Ana');
    });

    test('a live contract link by contact still counts as on file', () {
      final missing = MissingContractsService.find(
        contractors: contractors,
        contractLinks: [
          {'contact_id': 'c2'},
        ],
        liveDocumentIds: {'doc-live'},
      );
      expect(missing, isEmpty);
    });
  });
}
