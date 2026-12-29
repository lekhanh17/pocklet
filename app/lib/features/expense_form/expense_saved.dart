import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format.dart';
import '../../l10n/app_strings.dart';
import '../../models/budget.dart';
import '../../models/category.dart';
import '../../models/expense.dart';
import '../../providers/app_providers.dart';
import 'add_expense_screen.dart';

/// Mo man Sua khoan chi; luu xong thi bao ket qua nhu luc them moi.
/// Server chi bao moi nguong mot lan (BR-04): bo qua o day la mat luon canh bao.
Future<void> editExpense(BuildContext context, Expense expense) async {
  // Lay truoc khi mo form: sua sang ngay khac thi o vua bam bien mat khoi danh sach
  final messenger = ScaffoldMessenger.of(context);
  final container = ProviderScope.containerOf(context, listen: false);

  final result = await Navigator.of(context).push<ExpenseSaveResult>(
    MaterialPageRoute(
      builder: (_) => AddExpenseScreen(initialExpense: expense),
    ),
  );
  if (result == null) return;
  showExpenseSaved(
    messenger,
    container.read(categoriesProvider).valueOrNull,
    result,
  );
}

/// Bao da luu, kem canh bao ngan sach neu khoan chi vua lam cham nguong (FR-18).
void showExpenseSaved(
  ScaffoldMessengerState messenger,
  List<ExpenseCategory>? categories,
  ExpenseSaveResult result,
) {
  final names = {
    for (final category in categories ?? const <ExpenseCategory>[])
      category.id: category.name,
  };
  String nameOf(int? id) =>
      id == null ? tr.monthlyBudget : names[id] ?? ExpenseCategory.unknown.name;

  final lines = [
    tr.expenseSaved(
        formatVnd(result.expense.amount), nameOf(result.expense.categoryId)),
    for (final alert in result.budgetAlerts)
      alert.level == BudgetLevel.over
          ? tr.alertOver(nameOf(alert.categoryId), alert.percent)
          : tr.alertNear(nameOf(alert.categoryId), alert.percent),
  ];

  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(lines.join('\n')),
      duration: Duration(seconds: result.budgetAlerts.isEmpty ? 3 : 6),
    ));
}
