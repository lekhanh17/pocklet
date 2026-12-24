import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';

import '../../core/errors.dart';
import '../../core/format.dart';
import '../../l10n/app_strings.dart';
import '../../models/budget.dart';
import '../../providers/app_providers.dart';
import '../today/budget_goal_sheet.dart';

class BudgetsScreen extends ConsumerStatefulWidget {
  const BudgetsScreen({super.key});

  @override
  ConsumerState<BudgetsScreen> createState() => _BudgetsScreenState();
}

class _BudgetsScreenState extends ConsumerState<BudgetsScreen> {
  late DateTime _month = DateTime(
    DateTime.now().year,
    DateTime.now().month,
  );
  bool _savingBudget = false;
  Future<void> _editCategoryBudget(
    BudgetLine line,
    String name,
  ) async {
    final categoryId = line.categoryId;
    if (categoryId == null || _savingBudget) return;

    final month = _month;
    final formKey = GlobalKey<FormState>();
    int? enteredLimit;

    final result = await showDialog<int>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(tr.adjustLimitOf(name)),
        content: Form(
          key: formKey,
          child: TextFormField(
            initialValue: line.limit.toString(),
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
            ],
            decoration: InputDecoration(
              labelText: tr.newLimit,
              prefixText: tr.currencySymbolFirst ? '₫ ' : null,
              suffixText: tr.currencySymbolFirst ? null : '₫',
              border: OutlineInputBorder(),
            ),
            validator: (value) {
              final amount = int.tryParse(value ?? '');

              if (amount == null || amount < 1 || amount > 1000000000) {
                return tr.enterAmountRange;
              }

              return null;
            },
            onSaved: (value) {
              enteredLimit = int.parse(value!);
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(tr.cancel),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                formKey.currentState!.save();
                Navigator.pop(dialogContext, enteredLimit);
              }
            },
            child: Text(tr.save),
          ),
        ],
      ),
    );

    if (result == null || !mounted) return;

    setState(() => _savingBudget = true);

    try {
      await ref.read(expenseRepositoryProvider).setCategoryBudget(
            month,
            categoryId,
            result,
          );

      if (!mounted) return;

      refreshExpenseData(ref);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(tr.limitUpdated)),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tr.saveFailed(friendlyError(e))),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _savingBudget = false);
      }
    }
  }

  void _changeMonth(int offset) {
    setState(() {
      _month = DateTime(_month.year, _month.month + offset);
    });
  }

  @override
  Widget build(BuildContext context) {
    //Lấy ngân sách của tháng đang xem
    final budget = ref.watch(budgetOverviewProvider(_month));
    final categories = ref.watch(categoriesProvider);
    final today = ref.watch(todayProvider);
    final currentMonth = DateTime(today.year, today.month);

    return Scaffold(
      appBar: AppBar(title: Text(tr.budget)),
      body: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                tooltip: tr.previousMonth,
                onPressed: () => _changeMonth(-1),
                icon: const Icon(Icons.chevron_left),
              ),
              Text(
                tr.monthYear(_month),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              IconButton(
                tooltip: tr.nextMonth,
                onPressed: _month.isBefore(currentMonth)
                    ? () => _changeMonth(1)
                    : null,
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
          Expanded(
            child: budget.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => _errorView(
                error,
                () => ref.invalidate(budgetOverviewProvider(_month)),
              ),
              data: (overview) => categories.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stack) => _errorView(
                  error,
                  () => ref.invalidate(categoriesProvider),
                ),
                data: (list) {
                  final names = {
                    for (final category in list) category.id: category.name,
                  };

                  return ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              tr.totalBudget,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                          TextButton.icon(
                            onPressed: () => showBudgetGoalSheet(
                              context,
                              month: _month,
                              current: overview.total?.limit,
                            ),
                            icon: const Icon(Icons.edit_outlined),
                            label: Text(tr.setLimit),
                          ),
                        ],
                      ),
                      if (overview.total != null)
                        _budgetCard(tr.allSpending, overview.total!)
                      else
                        Padding(
                          padding: EdgeInsets.all(16),
                          child: Text(tr.noTotalBudget),
                        ),
                      const SizedBox(height: 24),
                      Text(
                        tr.budgetByCategory,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      if (overview.categories.isEmpty)
                        Padding(
                          padding: EdgeInsets.all(16),
                          child: Text(tr.noCategoryBudget),
                        ),
                      for (final line in overview.categories)
                        _budgetCard(
                          names[line.categoryId] ?? tr.other,
                          line,
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _errorView(Object error, VoidCallback retry) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(tr.loadFailedWith(friendlyError(error))),
          TextButton(
            onPressed: retry,
            child: Text(tr.retry),
          ),
        ],
      ),
    );
  }

  Widget _budgetCard(String title, BudgetLine line) {
    final Color color;
    final String status;
//Chọn nhãn và màu theo mức sử dụng
    switch (line.level) {
      case BudgetLevel.normal:
        color = Colors.green;
        status = tr.withinLimit;
        break;
      case BudgetLevel.warning:
        color = Colors.orange;
        status = tr.nearLimit;
        break;
      case BudgetLevel.over:
        color = Colors.red;
        status = tr.overLimit;
        break;
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            Text(tr.limitLine(formatVnd(line.limit))),
            Text(tr.spentLine(formatVnd(line.spent))),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: line.ratio.clamp(0.0, 1.0).toDouble(),
              color: color,
              minHeight: 8,
            ),
            const SizedBox(height: 8),
            Text(
              '$status • ${line.percent}%',
              style: TextStyle(color: color),
            ),
            const SizedBox(height: 4),
            Text(
              line.remaining >= 0
                  ? tr.remainingLine(formatVnd(line.remaining))
                  : tr.overLine(formatVnd(-line.remaining)),
            ),
            if (line.categoryId != null)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: _savingBudget
                      ? null
                      : () => _editCategoryBudget(line, title),
                  icon: const Icon(Icons.edit_outlined, size: 16),
                  label: Text(tr.adjustLimit),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
