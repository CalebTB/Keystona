import '../models/project_budget_item.dart';
import '../models/project_document_link.dart';
import '../services/project_budget_service.dart';
import '../project_documents_copy.dart';
import 'projdoc_format.dart';

/// The filter chips of ProjectDocs.
enum ProjdocFilter { all, receipt, permit, contract }

/// Pure grouping and counting for the project documents screen.
abstract final class ProjdocPresenter {
  /// Link types the "Permits & contracts" group holds.
  static const _paperwork = {'permit', 'contract'};

  static int count(List<ProjectDocumentLink> links, ProjdocFilter f) =>
      matching(links, f).length;

  static List<ProjectDocumentLink> matching(
    List<ProjectDocumentLink> links,
    ProjdocFilter f,
  ) =>
      switch (f) {
        ProjdocFilter.all => links,
        ProjdocFilter.receipt => [
            for (final l in links)
              if (l.linkType == 'receipt') l,
          ],
        ProjdocFilter.permit => [
            for (final l in links)
              if (l.linkType == 'permit') l,
          ],
        ProjdocFilter.contract => [
            for (final l in links)
              if (l.linkType == 'contract') l,
          ],
      };

  /// Permits and contracts, newest first.
  static List<ProjectDocumentLink> paperwork(List<ProjectDocumentLink> links) =>
      _sorted([
        for (final l in links)
          if (_paperwork.contains(l.linkType)) l,
      ]);

  static List<ProjectDocumentLink> receipts(List<ProjectDocumentLink> links) =>
      _sorted([
        for (final l in links)
          if (l.linkType == 'receipt') l,
      ]);

  /// Warranties, invoices and general documents.
  static List<ProjectDocumentLink> others(List<ProjectDocumentLink> links) =>
      _sorted([
        for (final l in links)
          if (l.linkType != 'receipt' && !_paperwork.contains(l.linkType)) l,
      ]);

  static List<ProjectDocumentLink> _sorted(List<ProjectDocumentLink> list) =>
      list..sort((a, b) => _dateOf(b).compareTo(_dateOf(a)));

  static DateTime _dateOf(ProjectDocumentLink l) =>
      l.documentCreatedAt ?? l.createdAt;

  /// Budget lines by the receipt document they point at.
  static Map<String, ProjectBudgetItem> itemsByReceipt(
    Iterable<ProjectBudgetItem> items,
  ) =>
      {
        for (final i in items)
          if (i.receiptDocumentId != null) i.receiptDocumentId!: i,
      };

  /// Money covered by a receipt and money spent, for "$4,480 OF $8,420".
  static ({double covered, double spent}) coverage(
    Iterable<ProjectBudgetItem> items,
  ) {
    final live = [
      for (final i in items)
        if (i.deletedAt == null) i,
    ];
    return (
      covered: ProjectBudgetService.sum(
        live.where((i) => i.receiptDocumentId != null).map((i) => i.amount),
      ),
      spent: ProjectBudgetService.sum(live.map((i) => i.amount)),
    );
  }

  /// `OCT 1 · VANITY + TOILET · FIXTURES` for a receipt linked to a line,
  /// else `OCT 1`.
  static String receiptMeta(ProjectDocumentLink link, ProjectBudgetItem? item) {
    if (item == null) return ProjdocFormat.shortDate(_dateOf(link));
    return [
      ProjdocFormat.shortDate(item.date),
      item.name.toUpperCase(),
      BudgetCategories.kitLabel(item.category).toUpperCase(),
    ].join(' · ');
  }

  /// `PERMIT · AUG 28` for documents without a purchase.
  static String paperworkMeta(ProjectDocumentLink link) => [
        DocumentLinkTypes.labelFor(link.linkType).toUpperCase(),
        ProjdocFormat.shortDate(_dateOf(link)),
      ].join(' · ');

  /// A stable key for a missing row (it has no id of its own).
  static String missingKey(MissingPaperwork m) =>
      m.itemId ?? m.tripId ?? m.projectContractorId ?? m.title;

  /// `ACE SUPPLY · OCT 3 · $330 · NOT PAID YET` for a purchase;
  /// `BEFORE THE FINAL PAYMENT` for a contract.
  static String missingMeta(MissingPaperwork m, ProjectBudgetItem? item) {
    if (m.kind == 'contract') return ProjectDocumentsCopy.contractFor;
    return [
      if (m.detail != null && m.detail!.trim().isNotEmpty)
        m.detail!.trim().toUpperCase(),
      if (m.date != null) ProjdocFormat.shortDate(m.date!),
      if (m.amount != null) ProjdocFormat.money(m.amount!),
      if (item != null && !item.isPaid) ProjectDocumentsCopy.notPaidYet,
    ].join(' · ');
  }

  /// `6 · 5 RECEIPTS, 1 PERMIT`; null when nothing is linked.
  static String? panelSummary(List<ProjectDocumentLink> links) {
    if (links.isEmpty) return null;
    final receipts = count(links, ProjdocFilter.receipt);
    final permits = count(links, ProjdocFilter.permit);
    final contracts = count(links, ProjdocFilter.contract);
    final parts = [
      if (receipts > 0) '$receipts ${receipts == 1 ? 'RECEIPT' : 'RECEIPTS'}',
      if (permits > 0) '$permits ${permits == 1 ? 'PERMIT' : 'PERMITS'}',
      if (contracts > 0)
        '$contracts ${contracts == 1 ? 'CONTRACT' : 'CONTRACTS'}',
    ];
    return parts.isEmpty
        ? '${links.length}'
        : '${links.length} · ${parts.join(', ')}';
  }
}
