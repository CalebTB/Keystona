/// Copy for ProjectDocs (5.20) and LinkDocs (5.23). Lines marked "invented"
/// are not drawn in the kit.
abstract final class ProjectDocumentsCopy {
  static const panelEmpty = 'NOTHING LINKED YET'; // invented
  static const panelError = 'COULD NOT LOAD'; // invented
  static const title = 'Documents';
  static const link = 'Link';
  static const loadError = "We couldn't load the documents."; // invented
  static const needsConnection =
      'You are offline. Try again once you are connected.'; // invented
  static const saveFailed = "Couldn't save that. Try again."; // invented
  static const caption = "Only what's tied to this project. Everything still "
      'lives in your';
  static const captionLink = 'Docs';
  static const captionEnd = 'too.';

  static String meta(int linked, int receipts, int permits, int contracts) =>
      '$linked LINKED · $receipts RECEIPTS · $permits '
      '${permits == 1 ? 'PERMIT' : 'PERMITS'} · $contracts CONTRACTS';

  // Missing card
  static String missingEyebrow(int n) => 'MISSING · $n';
  static const allCaughtUp = 'ALL CAUGHT UP';
  static const allCaughtUpTitle = 'Every purchase has its paperwork';
  static String missingTitle(int receipts, bool contract) {
    final purchases =
        '$receipts purchase${receipts == 1 ? ' has' : 's have'} no receipt';
    return contract ? '$purchases, and no contract yet' : purchases;
  }

  static const addReceipt = 'Add receipt';
  static const addContract = 'Add';
  static const added = 'Added ✓';
  static const notPaidYet = 'NOT PAID YET';
  static const contractFor = 'BEFORE THE FINAL PAYMENT';

  // Filters + groups
  static const filterAll = 'All';
  static const filterReceipts = 'Receipts';
  static const filterPermits = 'Permits';
  static const filterContracts = 'Contracts';
  static const groupPermitsContracts = 'PERMITS & CONTRACTS';
  static const groupReceipts = 'RECEIPTS';
  static const groupOther = 'OTHER DOCUMENTS'; // invented
  static String spentOf(String covered, String spent) =>
      '$covered OF $spent SPENT';
  static const tagPaid = 'PAID';
  static const tagNew = 'NEW';

  // Empty
  static const emptyTitle = 'No documents linked yet'; // invented
  static const emptyBody =
      'Link receipts, permits and contracts so everything for this project '
      'is in one place.'; // invented
  static const emptyAction = 'Link documents'; // invented
  static const filterEmpty = 'Nothing here yet.'; // invented

  // Unlink
  static const unlink = 'Remove link'; // invented
  static const changeType = 'Change type'; // invented
  static const openDocument = 'Open document'; // invented
  static String unlinkedSnack(String name) => '$name removed from this project.';

  // Link sheet
  static const sheetTitle = 'Link documents';
  static const cancel = 'Cancel';
  static const done = 'Done';
  static const scanNew = 'Scan or upload something new';
  static const scanNewNote = "IT'S SAVED TO DOCS AND LINKED HERE";
  static const search = 'Search your documents';
  static const chipAll = 'All';
  static const chipReceipts = 'Receipts';
  static const chipPermits = 'Permits';
  static const chipContracts = 'Contracts';
  static const chipWarranties = 'Warranties';
  static const alreadyOnProject = 'ALREADY ON THIS PROJECT';
  static const ctaNone = 'Pick documents to link';
  static String cta(int n) => 'Link $n ${n == 1 ? 'document' : 'documents'}';
  static const noMatch = 'No documents match.'; // invented
  static const noDocuments = 'Your Docs are empty.'; // invented
  static String linkedSnack(int n) =>
      '$n ${n == 1 ? 'document' : 'documents'} linked.'; // invented
  static String newLinkedSnack(int n) =>
      n == 1 ? 'Saved to Docs and linked here.' : '$n saved to Docs and linked here.';
}
