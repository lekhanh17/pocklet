import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/errors.dart';
import '../../core/format.dart';
import '../../models/category.dart';
import '../../providers/app_providers.dart';

// Dữ liệu cần để hiển thị thống kê một tháng.
class MonthlyStats {
  const MonthlyStats({
    required this.total,
    required this.previousTotal,
    required this.count,
    required this.byCategory,
    required this.categories,
  });

  final int total;
  final int previousTotal;
  final int count;
  final Map<int, int> byCategory;
  final Map<int, ExpenseCategory> categories;
}

// Tính lại khi dữ liệu lịch/ngân sách liên quan được làm mới. Lấy dữ liệu lịch
final monthlyStatsProvider =
    FutureProvider.autoDispose.family<MonthlyStats, DateTime>(
  (ref, month) async {
    final previousMonth = DateTime(month.year, month.month - 1);

    // Theo dõi dữ liệu lịch để tự cập nhật sau thêm/sửa/xóa.
    final current = await ref.watch(calendarMonthProvider(month).future);
    final previous =
        await ref.watch(calendarMonthProvider(previousMonth).future);
    final categories = await ref.watch(categoriesProvider.future);

    final repo = ref.watch(expenseRepositoryProvider);
    final expenses = await repo.getExpenses(
      from: month,
      to: DateTime(month.year, month.month + 1, 0),
    );

    final byCategory = <int, int>{};

    for (final expense in expenses) {
      byCategory[expense.categoryId] =
          (byCategory[expense.categoryId] ?? 0) + expense.amount;
    }

    return MonthlyStats(
      total: current.total,
      previousTotal: previous.total,
      count: expenses.length,
      byCategory: byCategory,
      categories: {
        for (final category in categories) category.id: category,
      },
    );
  },
);

class StatsScreen extends ConsumerStatefulWidget {
  const StatsScreen({super.key});

  @override
  ConsumerState<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends ConsumerState<StatsScreen> {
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
    final stats = ref.watch(monthlyStatsProvider(_month));
    //lấy ngày giờ từ máy đang chạy app
    final today = ref.watch(todayProvider);
    final currentMonth = DateTime(today.year, today.month);
    //so sánh tháng đang xem với tháng hiện tại. Nếu đang xem tháng cũ thì cho phép bấm sang tháng sau
    final canGoNext = _month.isBefore(currentMonth);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Thống kê'),
      ),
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
                onPressed: canGoNext ? () => _changeMonth(1) : null,
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
          Expanded(
            //hiển thị trạng thái
            child: stats.when(
              loading: () => const Center(
                child: CircularProgressIndicator(),
              ),
              error: (error, stack) => Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Không tải được thống kê. ${friendlyError(error)}'),
                    TextButton(
                      onPressed: () =>
                          ref.invalidate(monthlyStatsProvider(_month)),
                      child: const Text('Thử lại'),
                    ),
                  ],
                ),
              ),
              data: (data) => _buildContent(data),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(MonthlyStats data) {
    // Sắp xếp danh mục có tổng chi cao nhất lên đầu.
    final entries = data.byCategory.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final difference = data.total - data.previousTotal;

    final String comparison;
    if (data.previousTotal == 0) {
      comparison = 'Tháng trước không có chi tiêu, chưa tính tỷ lệ thay đổi.';
    } else if (difference == 0) {
      comparison = 'Bằng tháng trước.';
    } else {
      final percent = difference.abs() / data.previousTotal * 100;
      final direction = difference > 0 ? 'Tăng' : 'Giảm';

      comparison =
          '$direction ${formatVnd(difference.abs())} '
          '(${percent.toStringAsFixed(1)}%) so với tháng trước.';
    }

    return ListView(
      // Chừa chỗ cho thanh điều hướng của HomeShell.
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Tổng chi trong tháng'),
                const SizedBox(height: 8),
                Text(
                  formatVnd(data.total),
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 8),
                Text('${data.count} khoản chi'),
                const SizedBox(height: 12),
                Text('Tháng trước: ${formatVnd(data.previousTotal)}'),
                const SizedBox(height: 4),
                Text(comparison),
                const SizedBox(height: 8),
                const Text(
                  'So sánh tổng đã ghi nhận của hai tháng; '
                  'tháng hiện tại có thể chưa kết thúc.',
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Chi tiêu theo danh mục',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        if (entries.isEmpty)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Text('Tháng này chưa có khoản chi.'),
          ),
        for (final entry in entries)
          _categoryCard(
            category: data.categories[entry.key],
            amount: entry.value,
            total: data.total,
          ),
      ],
    );
  }

  Widget _categoryCard({
    required ExpenseCategory? category,
    required int amount,
    required int total,
  }) {
    final ratio = total == 0 ? 0.0 : amount / total;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Icon(
                  category?.icon ?? Icons.category,
                  color: category?.color,
                ),
                const SizedBox(width: 8),
                Expanded(child: Text(category?.name ?? 'Khác')),
                Text(formatVnd(amount)),
              ],
            ),
            const SizedBox(height: 12),
            // vẽ thanh tỉ lệ chi của mỗi danh mục
            LinearProgressIndicator(
              value: ratio,
              color: category?.color,
              minHeight: 8,
            ),
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerRight,
              child: Text('${(ratio * 100).toStringAsFixed(1)}%'),
            ),
          ],
        ),
      ),
    );
  }
}