import '../../../budget_copy.dart';
import '../../../budget_format.dart';
import '../../../models/project_budget_item.dart';
import '../../../models/project_budget_summary.dart';
import '../../../providers/budget_expense_draft.dart';
import '../../../services/project_budget_service.dart';

/// How the line is priced.
enum CostMode { quantity, total }

/// Units the quantity row offers, stored value first.
abstract final class BudgetUnits {
  static const List<({String value, String label})> all = [
    (value: 'each', label: 'each'),
    (value: 'box', label: 'box'),
    (value: 'bag', label: 'bag'),
    (value: 'sheet', label: 'sheet'),
    (value: 'sq ft', label: 'sq ft'),
    (value: 'ft', label: 'ft'),
    (value: 'gal', label: 'gal'),
    (value: 'hr', label: 'hour'),
  ];

  static const String defaultUnit = 'each';

  /// The category chips of the form, kit order (design stays hidden).
  static const List<String> categories = [
    'materials',
    'labor',
    'fixtures',
    'flooring',
    'permits',
    'equipment_rental',
    'other',
  ];

  static String label(String value) {
    for (final u in all) {
      if (u.value == value) return u.label;
    }
    return value;
  }
}

/// What adding the line does to its category: before, after and a note.
class ExpenseEffect {
  const ExpenseEffect({
    required this.before,
    required this.after,
    required this.planned,
    required this.note,
    required this.tone,
  });

  final double before;
  final double after;
  final double planned;
  final String note;
  final BudgetTone tone;
}

/// The values of the expense form and the rules on them (total, validity,
/// effect on the category). Plain Dart: the form widgets read and write it
/// and call `setState`.
class BudgetExpenseFields {
  BudgetExpenseFields({
    required this.category,
    required this.date,
  });

  /// Prefills from an existing line (edit mode).
  factory BudgetExpenseFields.fromItem(ProjectBudgetItem item) {
    final f = BudgetExpenseFields(category: item.category, date: item.date)
      ..name = item.name
      ..phaseId = item.phaseId
      ..isReturn = item.isReturn
      ..vendor = item.vendor ?? ''
      ..isPaid = item.isPaid
      ..isFee = item.isFee;
    final money = item.amount.abs();
    final qty = item.quantity;
    if (qty != null && qty > 0) {
      f
        ..mode = CostMode.quantity
        ..qty = BudgetFormat.field(qty)
        ..unit = item.unit ?? BudgetUnits.defaultUnit
        ..price = BudgetFormat.field(item.unitPrice ?? money / qty);
    } else {
      f
        ..mode = CostMode.total
        ..amount = BudgetFormat.field(money);
    }
    if (item.estimatedCost > 0) f.estimate = BudgetFormat.field(item.estimatedCost);
    return f;
  }

  String name = '';
  String category;
  String? phaseId;
  CostMode mode = CostMode.quantity;
  String qty = '1';
  String unit = BudgetUnits.defaultUnit;
  String price = '';
  String amount = '';
  bool isReturn = false;
  bool isFee = false;
  String vendor = '';
  DateTime date;
  bool isPaid = true;
  String estimate = '';

  /// Smallest quantity the stepper allows.
  static const int minQuantity = 0;

  int get quantity => BudgetFormat.parse(qty).round();

  double get unitPrice => BudgetFormat.parse(price);

  /// The line's money, always positive.
  double get rawAmount => mode == CostMode.quantity
      ? ProjectBudgetService.lineTotal(quantity.toDouble(), unitPrice)
      : ProjectBudgetService.round2(BudgetFormat.parse(amount));

  /// The money with its sign (a return is negative).
  double get signedTotal => isReturn ? -rawAmount : rawAmount;

  bool get isValid => name.trim().isNotEmpty && rawAmount > 0;

  double get estimated => BudgetFormat.parse(estimate);

  void stepQuantity(int by) {
    final next = quantity + by;
    qty = '${next < minQuantity ? minQuantity : next}';
  }

  /// `100 × $4.28` (or "ONE AMOUNT").
  String get math => mode == CostMode.quantity
      ? BudgetCopy.totalMath(
          '$quantity',
          unit,
          BudgetFormat.money2(unitPrice),
        )
      : BudgetCopy.oneAmount;

  ExpenseDraft toDraft() {
    final quantityMode = mode == CostMode.quantity;
    return ExpenseDraft(
      name: name.trim(),
      category: category,
      amount: rawAmount,
      purchasedOn: date,
      phaseId: phaseId,
      quantity: quantityMode ? quantity.toDouble() : null,
      unit: quantityMode ? unit : null,
      unitPrice: quantityMode ? unitPrice : null,
      isReturn: isReturn,
      isFee: isFee,
      vendor: vendor.trim().isEmpty ? null : vendor.trim(),
      isPaid: isPaid,
      estimatedCost: estimated > 0 ? estimated : null,
    );
  }

  /// What saving does to [category]. [line] is the category's current line
  /// (null when it has no plan and no spending); [editing] is the line being
  /// changed, whose old money is taken out first.
  ExpenseEffect effect(CategoryBudgetLine? line, {ProjectBudgetItem? editing}) {
    final planned = line?.planned ?? 0;
    var before = line?.spent ?? 0;
    if (editing != null && editing.category == category) {
      before = ProjectBudgetService.round2(before - editing.amount);
    }
    final after = ProjectBudgetService.round2(before + signedTotal);
    final label = BudgetCategories.kitLabel(category);
    if (planned <= 0) {
      return ExpenseEffect(
        before: before,
        after: after,
        planned: planned,
        note: BudgetCopy.noBudgetFor(label),
        tone: BudgetTone.none,
      );
    }
    final tone = ProjectBudgetService.toneFor(spent: after, planned: planned);
    final String note;
    if (isReturn) {
      note = BudgetCopy.givesBack(BudgetFormat.money2(-signedTotal), label);
    } else if (tone == BudgetTone.over) {
      note = BudgetCopy.putsOver(label, BudgetFormat.money2(after - planned));
    } else {
      note = BudgetCopy.afterNote(
        percent: BudgetFormat.percent(after, planned),
        budget: BudgetFormat.money2(planned),
        left: BudgetFormat.money2(planned - after),
      );
    }
    return ExpenseEffect(
      before: before,
      after: after,
      planned: planned,
      note: note,
      tone: tone,
    );
  }
}
