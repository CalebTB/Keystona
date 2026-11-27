/// Words on the Projects budget screens (BudgetTimeline, BudgetScale,
/// AddExpense), copied from the kit. Keep every string here.
abstract final class BudgetCopy {
  /// "1 LINE", "2 LINES": [noun] keeps its own case and gets an "S"/"s".
  static String _count(int n, String noun) {
    if (n == 1) return '$n $noun';
    final upper = noun == noun.toUpperCase();
    return '$n $noun${upper ? 'S' : 's'}';
  }

  // ── Top bar ──────────────────────────────────────────────────────────────

  static const String edit = 'Edit';
  static const String add = 'Add';
  static const String backToBudget = 'Budget';
  static const String budgetTitle = 'Budget';

  // ── Overview ─────────────────────────────────────────────────────────────

  static String eyebrow(String projectName) => projectName.toUpperCase();
  static String onHoldEyebrow(String projectName) =>
      '${projectName.toUpperCase()} · ON HOLD';
  static String of(String money) => 'of $money';
  static String leftNotPaid(String left, String notPaid) =>
      '$left LEFT · $notPaid NOT PAID YET';
  static String leftLines(String left, int lines, int trips) =>
      '$left LEFT · ${_count(lines, 'LINE')} ACROSS ${_count(trips, 'TRIP')}';
  static String overNotPaid(String over, String notPaid) =>
      '$over OVER · $notPaid NOT PAID YET';
  static String overLines(String over, int lines, int trips) =>
      '$over OVER · ${_count(lines, 'LINE')} ACROSS ${_count(trips, 'TRIP')}';
  static String overChip(String category, String over) =>
      '${category.toUpperCase()} $over OVER';
  static const String everyCategoryOnBudget = 'EVERY CATEGORY ON BUDGET';
  static const String overBudgetChip = 'OVER BUDGET';
  static const String noBudgetSet = 'NO BUDGET SET YET';

  static String ahead(String money) => '$money ahead of the plan.';
  static String behind(String money) => '$money behind the plan.';

  static const String legendSpent = 'SPENT';
  static const String legendPlan = 'PLAN BY PHASE';
  static const String legendTrips = 'ONE DOT PER STORE TRIP · BIGGER = MORE';

  static const String today = 'TODAY';
  static String capLabel(String money) => 'BUDGET $money';
  static String capWayUp(String money) => 'BUDGET $money · WAY UP ↑';

  static const String categoriesLabel = 'Categories';
  static String items(int n) => n == 1 ? '1 item' : '$n items';
  static String setAside(String money) => '$money set aside';
  static const String notStarted = 'Not started';

  // ── Category ─────────────────────────────────────────────────────────────

  static String categoryEyebrow(String category) =>
      'BUDGET · ${category.toUpperCase()}';
  static const String safetyNet = 'SAFETY NET';
  static String overPill(String money) => '$money OVER';
  static String leftPill(String money) => '$money LEFT';
  static const String nothingSpentYet = 'NOTHING SPENT YET';
  static String purchases(int n) => n == 1 ? '1 PURCHASE' : '$n PURCHASES';
  static String purchasesNotPaid(int n, String notPaid) =>
      '${purchases(n)} · $notPaid NOT PAID YET';
  static String purchasesAllPaid(int n) => '${purchases(n)} · ALL PAID';
  static String wentOver(String date, String name) =>
      'WENT OVER ON $date — ${name.toUpperCase()}';
  static const String hollowDot =
      'HOLLOW DOT = NOT PAID YET · TAP A PURCHASE TO CHANGE IT';

  static const String paid = 'PAID';
  static const String notPaid = 'NOT PAID';
  static const String receiptWord = 'RECEIPT';

  static const String noPurchases = 'No purchases yet.';
  static const String noPurchasesSafetyNet =
      'Nothing spent — this is your safety net for surprises behind the walls.';

  static String categoryOver(String category, String over) =>
      '$category is $over over.';
  static String contingencyUntouched(String money) =>
      'Contingency still has $money untouched.';
  static String coverFromContingency(String money) =>
      'Cover $money from contingency';
  static String movedFromContingency(String money) =>
      'Moved $money from contingency';
  static const String moveFailed = 'Couldn’t move the money. Try again.';

  static const String addAnExpense = 'Add an expense';

  // ── Receipt ──────────────────────────────────────────────────────────────

  static const String byTrip = 'By trip';
  static const String byItem = 'By item';
  static const String openAll = 'Open all';
  static const String foldAll = 'Fold all';
  static const String topEight = 'Top 8';
  static const String showAll = 'Show all';

  static String searchHint(int lines) =>
      'Search ${_count(lines, 'line')} — try “2×4” or “drywall”';
  static String noMatch(String query) => 'Nothing matches “$query”';

  static String receiptHead(int lines, int trips, String spent, String of) =>
      '${_count(lines, 'LINE')} · ${_count(trips, 'TRIP')} · $spent OF $of';
  static String receiptHeadNoTrips(int lines, String spent, String of) =>
      '${_count(lines, 'LINE')} · $spent OF $of';
  static String itemized(String category) =>
      '${category.toUpperCase()} · ITEMIZED';

  static String tripMeta(int lines, bool hasReceipt, {int? matches}) {
    final base =
        '${_count(lines, 'LINE')} · ${hasReceipt ? 'RECEIPT SAVED' : 'NO RECEIPT'}';
    return matches == null ? base : '$base · $matches MATCH';
  }

  static String returnName(String name) => 'Return · $name';
  static const String flatFee = 'FLAT FEE';
  static String quantityAt(String qty, String unitPrice) => '$qty @ $unitPrice';
  static String returnedAt(String qty, String unitPrice) =>
      'RETURNED $qty @ $unitPrice';
  static String itemTotals(String total, String parts, int trips) =>
      '$total TOTAL · $parts · ${_count(trips, 'TRIP')}';
  static String smallerItems(int n) =>
      '$n smaller ${n == 1 ? 'item' : 'items'}';

  static const String subtotal = 'SUBTOTAL';
  static const String matching = 'MATCHING';
  static const String returns = 'RETURNS';
  static const String budget = 'BUDGET';
  static const String left = 'LEFT';

  // ── Edit budget sheet ────────────────────────────────────────────────────

  static const String editSheetTitle = 'Edit budget.';
  static const String totalBudgetLabel = 'TOTAL BUDGET';
  static const String categoriesSection = 'Set aside per category';
  static const String save = 'Save';
  static const String cancel = 'Cancel';
  static const String saveFailed = 'Couldn’t save. Try again.';

  // ── Expense form ─────────────────────────────────────────────────────────

  static const String newExpenseTitle = 'New expense.';
  static const String editExpenseTitle = 'Edit expense.';
  static const String whatDidYouBuy = 'What did you buy';
  static const String whatHint = 'e.g. 2×4×8′ stud';
  static const String category = 'Category';
  static const String phase = 'Phase';
  static const String noPhase = 'No phase';
  static const String cost = 'Cost';
  static const String quantityTimesPrice = 'Quantity × price';
  static const String oneTotal = 'One total';
  static const String quantity = 'Quantity';
  static const String unit = 'Unit';
  static const String amount = 'Amount';
  static const String amountHelp = 'FOR LABOR, FEES, OR ANYTHING NOT COUNTED';
  static String pricePer(String unit) =>
      'PRICE PER ${unit == 'each' ? 'ONE' : unit.toUpperCase()}';
  static const String lessOne = 'One less';
  static const String moreOne = 'One more';
  static const String itsAReturn = 'It’s a return';
  static const String returnHelp = 'MONEY BACK · TAKES IT OFF THE TOTAL';
  static const String total = 'TOTAL';
  static const String moneyBack = 'MONEY BACK';
  static const String oneAmount = 'ONE AMOUNT';
  static String totalMath(String qty, String unit, String price) =>
      '$qty ${unit == 'each' ? '' : '$unit '}× $price'.toUpperCase();

  static String boughtBefore(String price, String unit) =>
      'Bought before · $price ${unit == 'each' ? 'each' : 'per $unit'}';
  static String boughtBeforeMeta(String vendor, String date, String quantity) =>
      [vendor, date, quantity].where((s) => s.isNotEmpty).join(' · ');
  static String ofThem(String qty) => '$qty OF THEM';
  static const String use = 'Use';
  static String sameAs(String date, String vendor) =>
      vendor.isEmpty ? 'SAME AS $date' : 'SAME AS $date AT $vendor';
  static String upFrom(String price, String date) => 'UP FROM $price ON $date';
  static String downFrom(String price, String date) =>
      'DOWN FROM $price ON $date';

  static String afterNote({
    required int percent,
    required String budget,
    required String left,
  }) => '$percent% OF $budget · $left LEFT';
  static String putsOver(String category, String over) =>
      'PUTS ${category.toUpperCase()} $over OVER BUDGET';
  static String givesBack(String money, String category) =>
      'GIVES $money BACK TO ${category.toUpperCase()}';
  static String noBudgetFor(String category) =>
      'NO BUDGET SET FOR ${category.toUpperCase()}';

  static const String paidAndReceipt = 'Paid & receipt';
  static const String where = 'Where';
  static const String whereHint = 'Store or contractor';
  static const String when = 'When';
  static const String paidInFull = 'Paid in full';
  static const String countsAsPaid = 'COUNTS AS PAID';
  static const String showsNotPaid = 'SHOWS AS NOT PAID YET · AMBER';
  static const String receipt = 'RECEIPT';
  static const String takeAPhoto = 'Take a photo';
  static const String receiptPhoto = 'Receipt photo';
  static const String savesToDocs = 'SAVES TO DOCS · RECEIPTS';
  static const String savedToDocs = 'SAVED TO DOCS · RECEIPTS';
  static const String cameraFailed = 'Couldn’t open the camera.';
  static const String removeReceipt = 'Remove receipt';
  static String tripsWithReceipt(int withReceipt, int trips) =>
      '$withReceipt OF ${_count(trips, 'STORE TRIP')} ON THIS PROJECT HAVE ONE';

  static const String compareToEstimate = 'Compare to an estimate';
  static const String youExpected = 'You expected';
  static String overBy(String m) => 'OVER BY $m';
  static String underBy(String m) => 'UNDER BY $m';
  static String saved(String m) => 'SAVED $m';
  static const String rightOn = 'RIGHT ON';

  static const String deleteExpense = 'Delete this expense';
  static String receiptName(String what) => 'Receipt · $what';
  static String added(String name) => 'Added $name';
  static String deleted(String name) => 'Deleted $name';
  static const String deleteFailed = 'Couldn’t delete. Try again.';
  static const String expenseSaveFailed =
      'Couldn’t save the expense. Try again.';
  static const String receiptFailed =
      'Saved, but the receipt photo didn’t upload. Try adding it again.';
  static const String undoFailed = 'Couldn’t undo that. Try again.';

  // ── Panel ────────────────────────────────────────────────────────────────

  static const String openFullBudget = 'Open the full budget';
  static const String panelEmpty = 'No budget yet.';
  static String panelOf(String spent, String planned) => '$spent OF $planned';
  static String panelOverFigure(String spent, String planned, String over) =>
      '$spent OF $planned · $over OVER';
  static String panelLeftFigure(String spent, String planned, String left) =>
      '$spent OF $planned · $left LEFT';

  // ── States ───────────────────────────────────────────────────────────────

  static const String loadFailedTitle = 'We couldn’t load the budget';
  static const String loadFailed = 'Check your connection and try again.';
  static const String needsConnection =
      'You’re offline. Connect to the internet to make changes.';
  static const String emptyTitle = 'No budget yet';
  static const String emptyBody =
      'Add an expense, or set aside money for a category, and the budget fills in.';
  static const String setAsideMoney = 'Set aside money';
  static const String projectMissing = 'This project is no longer here.';
}
