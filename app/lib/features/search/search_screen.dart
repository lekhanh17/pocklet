import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/errors.dart';
import '../../core/format.dart';
import '../../models/category.dart';
import '../../models/expense.dart';
import '../../providers/app_providers.dart';
import '../expense_form/add_expense_screen.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key, required this.month});

  final DateTime month;

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();

  List<Expense> _expenses = [];
  Map<int, ExpenseCategory> _categories = {};

  bool _loading = true;
  String? _error;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final repo = ref.read(expenseRepositoryProvider);
      final month = widget.month;

      final categories = await repo.getCategories();
      final expenses = await repo.getExpenses(
        from: DateTime(month.year, month.month, 1),
        to: DateTime(month.year, month.month + 1, 0),
      );

      if (!mounted) return;

      setState(() {
        _expenses = expenses;
        _categories = {
          for (final category in categories) category.id: category,
        };
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = friendlyError(e);
        _loading = false;
      });
    }
  }

  Future<void> _openExpense(Expense expense) async {
    await Navigator.of(context).push(
      MaterialPageRoute<ExpenseSaveResult>(
        builder: (_) => AddExpenseScreen(initialExpense: expense),
      ),
    );

    // Khi quay về, lấy lại dữ liệu vì khoản chi có thể đã sửa/xóa.
    if (!mounted) return;
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final keyword = _query.trim().toLowerCase();

    final results = _expenses.where((expense) {
      final note = (expense.note ?? '').toLowerCase();
      final category =
          (_categories[expense.categoryId]?.name ?? '').toLowerCase();

      return note.contains(keyword) || category.contains(keyword);
    }).toList();

    final total = results.fold<int>(
      0,
      (sum, expense) => sum + expense.amount,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Tìm kiếm tháng ${widget.month.month}/${widget.month.year}',
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _controller,
              onChanged: (value) => setState(() => _query = value),
              decoration: InputDecoration(
                hintText: 'Ghi chú hoặc tên danh mục',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Xóa từ khóa',
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          _controller.clear();
                          setState(() => _query = '');
                        },
                      ),
                border: const OutlineInputBorder(),
              ),
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(_error!),
                            TextButton(
                              onPressed: _load,
                              child: const Text('Thử lại'),
                            ),
                          ],
                        ),
                      )
                    : Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            child: Text(
                              '${results.length} khoản chi'
                              ' • Tổng ${formatVnd(total)}',
                            ),
                          ),
                          Expanded(
                            child: results.isEmpty
                                ? const Center(
                                    child: Text('Không có khoản chi phù hợp'),
                                  )
                                : ListView.separated(
                                    itemCount: results.length,
                                    separatorBuilder: (_, __) =>
                                        const Divider(height: 1),
                                    itemBuilder: (context, index) {
                                      final expense = results[index];
                                      final category =
                                          _categories[expense.categoryId];
                                      final note = expense.note?.trim();

                                      return ListTile(
                                        leading: Icon(
                                          category?.icon ?? Icons.receipt_long,
                                          color: category?.color,
                                        ),
                                        title: Text(
                                          note == null || note.isEmpty
                                              ? category?.name ?? 'Khoản chi'
                                              : note,
                                        ),
                                        subtitle: Text(
                                          '${category?.name ?? 'Khác'}'
                                          ' • ${expense.spentAt.day}/'
                                          '${expense.spentAt.month}/'
                                          '${expense.spentAt.year}',
                                        ),
                                        trailing: Text(
                                          formatVnd(expense.amount),
                                        ),
                                        onTap: () => _openExpense(expense),
                                      );
                                    },
                                  ),
                          ),
                        ],
                      ),
          ),
        ],
      ),
    );
  }
}
