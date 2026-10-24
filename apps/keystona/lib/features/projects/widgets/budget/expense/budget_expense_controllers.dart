import 'package:flutter/widgets.dart';

import 'budget_expense_fields.dart';

/// The text controllers of the expense form. Owned by the form's State
/// (created in `initState`, disposed with it).
class BudgetExpenseControllers {
  BudgetExpenseControllers(BudgetExpenseFields f)
      : name = TextEditingController(text: f.name),
        qty = TextEditingController(text: f.qty),
        price = TextEditingController(text: f.price),
        amount = TextEditingController(text: f.amount),
        vendor = TextEditingController(text: f.vendor),
        estimate = TextEditingController(text: f.estimate);

  final TextEditingController name;
  final TextEditingController qty;
  final TextEditingController price;
  final TextEditingController amount;
  final TextEditingController vendor;
  final TextEditingController estimate;

  void dispose() {
    name.dispose();
    qty.dispose();
    price.dispose();
    amount.dispose();
    vendor.dispose();
    estimate.dispose();
  }
}
