/// Copy for the project contractor screens (kit 5.17 / 5.18). Sentences the
/// kit does not draw are marked "invented" for the report.
abstract final class ContractorsCopy {
  // ── Shared ───────────────────────────────────────────────────────────────
  static const panelEmpty = 'ADD THE PEOPLE ON THIS JOB'; // invented
  static const panelError = 'TAP TO TRY AGAIN'; // invented
  static const title = 'Contractors';
  static const add = '+ Add';
  static const edit = 'Edit';
  static const loadError = "We couldn't load the contractors.";
  static const notFoundTitle = 'Contractor not found'; // invented
  static const notFoundBody =
      'They may have been removed from this project.'; // invented
  static const needsConnection =
      'You are offline. Try again once you are connected.'; // invented
  static const saveFailed = "Couldn't save that. Try again."; // invented
  static const sharedListNote =
      'CONTRACTORS LIVE IN ONE SHARED LIST · ADD ONE HERE AND IT SHOWS IN '
      'EMERGENCY TOO';

  // ── List ─────────────────────────────────────────────────────────────────
  static const onSiteToday = 'On site today';
  static const done = 'Done';
  static const pinnedInEmergency = 'Pinned in Emergency';
  static const emptyTitle = 'No contractors yet'; // invented
  static const emptyBody =
      'Add the people working on this project. They live in one shared list, '
      'so they show up in Emergency too.'; // invented
  static const emptyAction = 'Add a contractor'; // invented

  static String summary(int count, String contracted, String paid) =>
      '$count ON THIS JOB · $contracted CONTRACTED · $paid PAID';

  static String paidOf(String paid, String total) => '$paid of $total paid';
  static String paidInFull(String total) => '$total · paid in full';
  static String ofPaid(String total) => 'of $total paid';
  static const paidWord = 'paid';
  static String paidOnly(String paid) => '$paid paid'; // invented
  static String notPaidYet(String total) => '$total · not paid yet';

  static String rateQuestion(String name, String phase) =>
      'How did $name do on the $phase?';
  static String rateQuestionPlain(String name) => 'How did $name do?';
  static const rateLabels = ['Poor', 'Fair', 'Good', 'Great', 'Excellent'];
  static String starLabel(int n) => '$n star${n > 1 ? 's' : ''} — '
      '${rateLabels[n - 1]}';
  static String rateNoteBefore(String? wrapped) => wrapped == null
      ? 'ONLY YOU SEE THIS'
      : 'THEIR PHASE WRAPPED $wrapped · ONLY YOU SEE THIS';
  static String rateNoteAfter(int stars) =>
      '${rateLabels[stars - 1].toUpperCase()} · SAVED TO THEIR CARD · YOU CAN '
      'CHANGE IT LATER';

  // ── Add flow ─────────────────────────────────────────────────────────────
  static const pickTitle = 'Add a contractor'; // invented
  static const pickSearch = 'Search your contacts'; // invented
  static const pickNew = 'New contact'; // invented
  static const pickNewNote = 'SAVED TO THE SHARED LIST'; // invented
  static const pickNone = 'Everyone in your contacts is already on this job.';
  static const pickCancel = 'Cancel';
  static const pickLoadError = "We couldn't load your contacts."; // invented
  static String linkedSnack(String name) => '$name added to this project.';

  // ── Detail ───────────────────────────────────────────────────────────────
  static const back = 'Contractors';
  static const call = 'Call';
  static const text = 'Text';
  static const email = 'Email';
  static const onThisProject = 'On this project';
  static const noPhase = 'On this project'; // invented
  static const deposit = 'Deposit';
  static const balance = 'Balance';
  static const noReceipt = 'No receipt';
  static String markLabelPaid(String label) => 'Mark ${label.toLowerCase()} paid';
  static const undo = 'Undo';
  static const otherPayment = 'Other payment';
  static const addPayment = 'Add a payment'; // invented
  static const noPayments =
      'NO PAYMENTS YET · ADD THE DEPOSIT AND BALANCE'; // invented
  static String paidMeta(String date, String? method) =>
      method == null || method.isEmpty ? 'PAID $date' : 'PAID $date · $method';
  static String dueMeta(String date) => 'DUE $date';
  static const noDate = 'NO DUE DATE'; // invented

  static const whenTheyreHere = "When they're here";
  static const days = 'Days';
  static const hours = 'Hours';
  static const siteNotes = 'Notes'; // kit: NEXT UP / GATE CODE (free text)

  static String inYourNotes(int n) => 'In your notes · $n';
  static const allNotes = 'All notes';

  static const paperwork = 'Paperwork';
  static const insurance = 'Liability insurance';
  static String insuranceOnFile(String until) => 'ON FILE · GOOD UNTIL $until';
  static String insuranceExpired(String on) => 'EXPIRED $on'; // invented
  static const insuranceNone = 'NOT ON FILE YET'; // invented
  static const license = 'Contractor license';
  static String licenseChecked(String on) => 'CHECKED $on';
  static const licenseNone = 'NOT CHECKED YET'; // invented
  static const contractOnFile = 'Written contract';
  static const contractOnFileMeta = 'ON FILE IN THIS PROJECT'; // invented
  static const noContract = 'No written contract yet';
  static const noContractMeta =
      'ADD THE QUOTE OR CONTRACT BEFORE THE FINAL PAYMENT';

  static const contact = 'Contact';
  static const phone = 'Phone';
  static const emailLabel = 'Email';
  static const foundThem = 'Found them';
  static const alsoDid = 'Also did';
  static const remove = 'Remove from this project';
  static String removedSnack(String name) =>
      '$name removed from this project.';

  // ── Edit sheet ───────────────────────────────────────────────────────────
  static const editTitle = 'Edit contractor'; // invented
  static const save = 'Save';
  static const cancel = 'Cancel';
  static const role = 'What they do';
  static const roleHint = 'install, rough-in, demo'; // invented
  static const phase = 'Phase';
  static const noPhaseOption = 'No phase';
  static const contractAmount = 'Contract amount';
  static const found = 'Found them';
  static const foundHint = 'Neighbor referral'; // invented
  static const siteDays = 'Days on site';
  static const siteDaysHint = 'Mon – Thu'; // invented
  static const siteHours = 'Hours';
  static const siteHoursHint = '8 AM – 4 PM'; // invented
  static const siteNotesLabel = 'Site notes';
  static const siteNotesHint = 'Next up, access, gate code'; // invented
  static const insuranceUntil = 'Insurance good until';
  static const licenseOn = 'License checked on';
  static const reviewNotes = 'Private review';
  static const reviewHint = 'Only you see this'; // invented
  static const clearDate = 'Clear'; // invented

  // ── Payment sheet ────────────────────────────────────────────────────────
  static const paymentTitleNew = 'New payment'; // invented
  static const paymentTitleEdit = 'Edit payment'; // invented
  static const paymentLabel = 'What for';
  static const addWhat = 'Say what it was for.';
  static const addAmount = 'Add an amount.';
  static const paymentLabelHint = 'Deposit, balance'; // invented
  static const paymentAmount = 'Amount';
  static const paymentDue = 'Due on';
  static const paymentPaid = 'Paid on';
  static const paymentMethod = 'How you paid';
  static const paymentMethodHint = 'Zelle, check'; // invented
  static const paymentDelete = 'Delete this payment'; // invented
  static String paymentDeletedSnack(String label) => '$label deleted.';

  // ── Other payment (an expense) ───────────────────────────────────────────
  static const expenseTitle = 'Other payment';
  static const expenseWhat = 'What was it for';
  static const expenseWhatHint = 'Extra tile, change order'; // invented
  static const expenseAmount = 'Amount';
  static const expenseWhen = 'When';
  static const expensePaid = 'Paid in full';
  static const expensePaidOn = 'COUNTS AS PAID';
  static const expensePaidOff = 'SHOWS AS NOT PAID YET';
  static const expenseNote =
      'ADDED TO THE BUDGET UNDER LABOR · NOT PART OF THE CONTRACT TOTAL';
  static String expenseDefaultName(String who) => '$who payment'; // invented
  static String expenseSaved(String amount) => '$amount added to the budget.';
}
