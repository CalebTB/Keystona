import 'package:flutter/widgets.dart';

import '../../providers/budget_data.dart';
import 'budget_edit_form.dart';
import 'budget_sheet.dart';

/// Opens the "Edit budget." sheet.
abstract final class BudgetEditSheet {
  static Future<void> show(
    BuildContext context, {
    required String projectId,
    required BudgetData data,
  }) {
    return BudgetSheet.show<void>(
      context,
      builder: (sheetContext) => BudgetEditForm(
        projectId: projectId,
        data: data,
        onClose: () => Navigator.of(sheetContext).pop(),
      ),
    );
  }
}
