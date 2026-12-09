import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/errors.dart';
import '../../core/format.dart';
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
      appBar: AppBar(title: const Text('Ngân sách')),
      body: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                tooltip: 'Tháng trước',
                onPressed: () => _changeMonth(-1),
                icon: const Icon(Icons.chevron_left),
              ),
              Text(
                'Tháng ${_month.month}/${_month.year}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              IconButton(
                tooltip: 'Tháng sau',
                onPressed: _month.isBefore(currentMonth)
                    ? () => _changeMonth(1)
                    : null,
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
          Expanded(
            child: budget.when(
              loading: () =>
                  const Center(child: CircularProgressIndicator()),
              error: (error, stack) => _errorView(
                error,
                () => ref.invalidate(budgetOverviewProvider(_month)),
              ),
              data: (overview) => categories.when(
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (error, stack) => _errorView(
                  error,
                  () => ref.invalidate(categoriesProvider),
                ),
                data: (list) {
                  final names = {
                    for (final category in list)
                      category.id: category.name,
                  };

                  return ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Ngân sách tổng',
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
                            label: const Text('Đặt hạn mức'),
                          ),
                        ],
                      ),
                      if (overview.total != null)
                        _budgetCard('Toàn bộ chi tiêu', overview.total!)
                      else
                        const Padding(
                          padding: EdgeInsets.all(16),
                          child: Text('Tháng này chưa đặt ngân sách tổng.'),
                        ),
                      const SizedBox(height: 24),
                      Text(
                        'Ngân sách theo danh mục',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      if (overview.categories.isEmpty)
                        const Padding(
                          padding: EdgeInsets.all(16),
                          child: Text('Chưa đặt ngân sách danh mục.'),
                        ),
                      for (final line in overview.categories)
                        _budgetCard(
                          names[line.categoryId] ?? 'Khác',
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
          Text('Không tải được dữ liệu. ${friendlyError(error)}'),
          TextButton(
            onPressed: retry,
            child: const Text('Thử lại'),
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
        status = 'Trong hạn mức';
        break;
      case BudgetLevel.warning:
        color = Colors.orange;
        status = 'Sắp hết ngân sách';
        break;
      case BudgetLevel.over:
        color = Colors.red;
        status = 'Vượt ngân sách';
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
            Text('Hạn mức: ${formatVnd(line.limit)}'),
            Text('Đã chi: ${formatVnd(line.spent)}'),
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
                  ? 'Còn lại: ${formatVnd(line.remaining)}'
                  : 'Vượt: ${formatVnd(-line.remaining)}',
            ),
          ],
        ),
      ),
    );
  }
}