import 'dart:math';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/date_utils.dart';
import '../../core/errors.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../l10n/app_strings.dart';
import '../../models/category.dart';
import '../../models/income.dart';
import '../../providers/app_providers.dart';
import 'income_sheet.dart';

// Dữ liệu cần để hiển thị thống kê một tháng.
class MonthlyStats {
  const MonthlyStats({
    required this.total,
    required this.previousTotal,
    required this.count,
    required this.byCategory,
    required this.categories,
    required this.dailyTotals,
    required this.incomes,
    this.dailyBudget,
  });

  /// Tổng chi trong tháng.
  final int total;
  final int previousTotal;
  final int count;
  final Map<int, int> byCategory;
  final Map<int, ExpenseCategory> categories;

  /// Tổng chi từng ngày: phần tử 0 là ngày 1.
  final List<int> dailyTotals;

  /// Khoản thu trong tháng, mới nhất trước.
  final List<Income> incomes;

  /// Mục tiêu chi tháng chia đều cho số ngày; null nếu chưa đặt mục tiêu.
  final int? dailyBudget;

  int get incomeTotal => incomes.fold(0, (sum, i) => sum + i.amount);

  /// Thu trừ chi; âm là tiêu quá số đã thu.
  int get balance => incomeTotal - total;
}

/// Gom tổng chi theo từng ngày trong tháng (phần tử 0 là ngày 1).
List<int> dailyTotalsOf(DateTime month, Iterable<({DateTime at, int amount})> items) {
  final days = daysInMonth(month.year, month.month);
  final totals = List<int>.filled(days, 0);
  for (final item in items) {
    if (item.at.year != month.year || item.at.month != month.month) continue;
    totals[item.at.day - 1] += item.amount;
  }
  return totals;
}

// Tính lại khi dữ liệu lịch/ngân sách/khoản thu liên quan được làm mới.
final monthlyStatsProvider =
    FutureProvider.autoDispose.family<MonthlyStats, DateTime>(
  (ref, month) async {
    final previousMonth = DateTime(month.year, month.month - 1);

    // Theo dõi dữ liệu lịch để tự cập nhật sau thêm/sửa/xóa.
    final current = await ref.watch(calendarMonthProvider(month).future);
    final previous =
        await ref.watch(calendarMonthProvider(previousMonth).future);
    final categories = await ref.watch(categoriesProvider.future);
    final incomes = await ref.watch(monthIncomesProvider(month).future);
    final budget = await ref.watch(budgetOverviewProvider(month).future);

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

    final limit = budget.total?.limit;

    return MonthlyStats(
      total: current.total,
      previousTotal: previous.total,
      count: expenses.length,
      byCategory: byCategory,
      categories: {
        for (final category in categories) category.id: category,
      },
      dailyTotals: dailyTotalsOf(
        month,
        expenses.map((e) => (at: e.spentAt, amount: e.amount)),
      ),
      incomes: incomes,
      dailyBudget:
          limit == null ? null : limit ~/ daysInMonth(month.year, month.month),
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

  Future<void> _openIncome([Income? income]) async {
    final message =
        await showIncomeSheet(context, income: income, month: _month);
    if (message == null || !mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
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
        title: Text(tr.stats),
        actions: [
          IconButton(
            tooltip: tr.addIncome,
            onPressed: () => _openIncome(),
            icon: const Icon(Icons.add_circle_outline),
          ),
        ],
      ),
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
                onPressed: canGoNext ? () => _changeMonth(1) : null,
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
          Expanded(
            //hiển thị trạng thái
            child: stats.when(
              // Sửa khoản thu xong thì giữ nội dung cũ trong lúc tải lại,
              // không nhảy về đầu trang. Đang lỗi thì hiện vòng xoay.
              skipLoadingOnReload: !stats.hasError,
              skipLoadingOnRefresh: !stats.hasError,
              loading: () => const Center(
                child: CircularProgressIndicator(),
              ),
              error: (error, stack) => Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(tr.statsLoadFailed(friendlyError(error))),
                    TextButton(
                      // Lỗi nằm ở lịch, ngân sách, danh mục... mà màn này
                      // lấy lại từ bộ nhớ, nên phải tải lại từ các nguồn đó.
                      onPressed: () {
                        refreshExpenseData(ref);
                        ref.invalidate(monthlyStatsProvider(_month));
                      },
                      child: Text(tr.retry),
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
      comparison = tr.noPreviousSpending;
    } else if (difference == 0) {
      comparison = tr.sameAsPrevious;
    } else {
      final percent = difference.abs() / data.previousTotal * 100;
      comparison = tr.comparison(
          difference > 0, formatVnd(difference.abs()), percent.toStringAsFixed(1));
    }

    final titleStyle = Theme.of(context).textTheme.titleMedium;

    return ListView(
      // Chừa chỗ cho thanh điều hướng của HomeShell.
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
      children: [
        _balanceCard(data),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tr.totalSpentInMonth),
                const SizedBox(height: 8),
                Text(
                  formatVnd(data.total),
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 8),
                Text(tr.expenseCount(data.count)),
                const SizedBox(height: 12),
                Text(tr.previousMonthTotal(formatVnd(data.previousTotal))),
                const SizedBox(height: 4),
                Text(comparison),
                const SizedBox(height: 8),
                Text(
                  tr.comparisonNote,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(tr.spendingByDay, style: titleStyle),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 20, 12, 12),
            child: _DailyChart(
              dailyTotals: data.dailyTotals,
              dailyBudget: data.dailyBudget,
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(tr.spendingByCategory, style: titleStyle),
        const SizedBox(height: 8),
        if (entries.isEmpty)
          Padding(
            padding: EdgeInsets.all(24),
            child: Text(tr.noExpensesThisMonth),
          )
        else
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: _CategoryPie(
                entries: entries,
                categories: data.categories,
                total: data.total,
              ),
            ),
          ),
        for (final entry in entries)
          _categoryCard(
            category: data.categories[entry.key],
            amount: entry.value,
            total: data.total,
          ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(child: Text(tr.incomes, style: titleStyle)),
            TextButton.icon(
              onPressed: () => _openIncome(),
              icon: const Icon(Icons.add),
              label: Text(tr.add),
            ),
          ],
        ),
        if (data.incomes.isEmpty)
          Padding(
            padding: EdgeInsets.all(24),
            child: Text(tr.noIncomesThisMonth),
          ),
        for (final income in data.incomes) _incomeTile(income),
      ],
    );
  }

  /// Thu, chi, còn lại của tháng.
  Widget _balanceCard(MonthlyStats data) {
    final balance = data.balance;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                _amountColumn(tr.income, data.incomeTotal, AppColors.primary),
                _amountColumn(tr.spent, data.total, AppColors.danger),
                _amountColumn(
                  tr.balance,
                  balance,
                  balance < 0 ? AppColors.danger : AppColors.ink,
                ),
              ],
            ),
            if (data.incomes.isEmpty) ...[
              const SizedBox(height: 12),
              Text(
                tr.incomePrompt,
                style: AppText.caption.copyWith(color: AppColors.inkMuted48),
              ),
            ] else if (balance < 0) ...[
              const SizedBox(height: 12),
              Text(
                tr.overspentIncome(formatVnd(-balance)),
                style: AppText.caption.copyWith(color: AppColors.danger),
              ),
            ],
            const SizedBox(height: 12),
            FilledButton.tonalIcon(
              onPressed: () => _openIncome(),
              icon: const Icon(Icons.add),
              label: Text(tr.addIncome),
            ),
          ],
        ),
      ),
    );
  }

  Widget _amountColumn(String label, int amount, Color color) {
    return Expanded(
      child: Column(
        children: [
          Text(label,
              style: AppText.caption.copyWith(color: AppColors.inkMuted48)),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              amount < 0 ? '-${formatShort(-amount)}' : formatShort(amount),
              style: AppText.bodyStrong.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }

  Widget _incomeTile(Income income) {
    final note = income.note;
    return Card(
      child: ListTile(
        onTap: () => _openIncome(income),
        leading: const CircleAvatar(
          backgroundColor: AppColors.primaryOnDark,
          child: Icon(Icons.savings_outlined, color: AppColors.primary),
        ),
        title: Text(incomeSourceLabel(income.source)),
        subtitle: Text(note == null
            ? formatFullDay(income.receivedAt)
            : '${formatFullDay(income.receivedAt)} · $note'),
        trailing: Text(
          '+${formatVnd(income.amount)}',
          style: AppText.captionStrong.copyWith(color: AppColors.primary),
        ),
      ),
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
                Expanded(child: Text(category?.name ?? tr.other)),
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

/// Biểu đồ cột tổng chi từng ngày (fl_chart). Đường gạch là mức chi mỗi ngày theo mục tiêu.
class _DailyChart extends StatelessWidget {
  const _DailyChart({required this.dailyTotals, this.dailyBudget});

  final List<int> dailyTotals;
  final int? dailyBudget;

  @override
  Widget build(BuildContext context) {
    final maxSpent = dailyTotals.fold<int>(0, max);
    if (maxSpent == 0) {
      return SizedBox(
        height: 80,
        child: Center(child: Text(tr.noExpensesInChart)),
      );
    }

    final budget = dailyBudget;
    final top = max(maxSpent, budget ?? 0) * 1.15;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 180,
          child: BarChart(
            BarChartData(
              maxY: top,
              minY: 0,
              alignment: BarChartAlignment.spaceBetween,
              gridData: FlGridData(show: false),
              borderData: FlBorderData(show: false),
              titlesData: FlTitlesData(
                leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles:
                    AxisTitles(sideTitles: SideTitles(showTitles: false)),
                topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 22,
                    interval: 1,
                    getTitlesWidget: (value, meta) {
                      final day = value.toInt();
                      // Chỉ ghi ngày 1, 5, 10, 15... cho đỡ rối
                      if (day != 1 && day % 5 != 0) {
                        return const SizedBox.shrink();
                      }
                      return Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          '$day',
                          style: AppText.finePrint
                              .copyWith(color: AppColors.inkMuted48),
                        ),
                      );
                    },
                  ),
                ),
              ),
              barTouchData: BarTouchData(
                touchTooltipData: BarTouchTooltipData(
                  getTooltipColor: (_) => AppColors.tile1,
                  getTooltipItem: (group, groupIndex, rod, rodIndex) =>
                      BarTooltipItem(
                    tr.chartDay(group.x, formatVnd(rod.toY.round())),
                    const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
              ),
              extraLinesData: ExtraLinesData(
                horizontalLines: [
                  if (budget != null && budget > 0)
                    HorizontalLine(
                      y: budget.toDouble(),
                      color: AppColors.warning,
                      strokeWidth: 1.5,
                      dashArray: [6, 4],
                    ),
                ],
              ),
              barGroups: [
                for (var i = 0; i < dailyTotals.length; i++)
                  BarChartGroupData(
                    x: i + 1,
                    barRods: [
                      BarChartRodData(
                        toY: dailyTotals[i].toDouble(),
                        width: 6,
                        color: budget != null && dailyTotals[i] > budget
                            ? AppColors.danger
                            : AppColors.primary,
                        borderRadius:
                            const BorderRadius.vertical(top: Radius.circular(3)),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
        if (budget != null && budget > 0) ...[
          const SizedBox(height: 8),
          Text(
            tr.chartLegend(formatVnd(budget)),
            style: AppText.finePrint.copyWith(color: AppColors.inkMuted48),
          ),
        ],
      ],
    );
  }
}

/// Biểu đồ tròn tỷ lệ chi theo danh mục (fl_chart).
class _CategoryPie extends StatelessWidget {
  const _CategoryPie({
    required this.entries,
    required this.categories,
    required this.total,
  });

  final List<MapEntry<int, int>> entries;
  final Map<int, ExpenseCategory> categories;
  final int total;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 190,
      child: Stack(
        alignment: Alignment.center,
        children: [
          PieChart(
            PieChartData(
              sectionsSpace: 2,
              centerSpaceRadius: 48,
              sections: [
                for (final entry in entries)
                  PieChartSectionData(
                    value: entry.value.toDouble(),
                    color: (categories[entry.key] ?? ExpenseCategory.unknown)
                        .color,
                    radius: 42,
                    // Lát nhỏ hơn 8% thì không ghi số cho đỡ chồng chữ
                    title: total == 0 || entry.value * 100 / total < 8
                        ? ''
                        : '${(entry.value * 100 / total).round()}%',
                    titleStyle: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
              ],
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(tr.totalSpent,
                  style:
                      AppText.finePrint.copyWith(color: AppColors.inkMuted48)),
              Text(formatShort(total), style: AppText.bodyStrong),
            ],
          ),
        ],
      ),
    );
  }
}