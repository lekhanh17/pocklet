import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/errors.dart';
import '../../models/category.dart';
import '../../providers/app_providers.dart';

class CategoriesScreen extends ConsumerStatefulWidget {
  const CategoriesScreen({super.key});

  @override
  ConsumerState<CategoriesScreen> createState() =>
      _CategoriesScreenState();
}

class _CategoriesScreenState extends ConsumerState<CategoriesScreen> {
  bool _busy = false;

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // Dùng chung cho thêm, sửa và xóa.
  Future<void> _perform(
    Future<void> Function() action,
    String successMessage,
  ) async {
    if (_busy) return;

    setState(() => _busy = true);

    try {
      await action();

      if (!mounted) return;

      ref.invalidate(categoriesProvider);
      refreshExpenseData(ref);
      _showMessage(successMessage);
    } catch (e) {
      if (!mounted) return;
      _showMessage(friendlyError(e));
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _editCategory([ExpenseCategory? category]) async {
    if (_busy) return;

    final formKey = GlobalKey<FormState>();
    String? enteredName;

    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          category == null ? 'Thêm danh mục' : 'Sửa danh mục',
        ),
        content: Form(
          key: formKey,
          child: TextFormField(
            initialValue: category?.name ?? '',
            autofocus: true,
            maxLength: 50,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Tên danh mục',
              border: OutlineInputBorder(),
            ),
            validator: (value) {
              final text = value?.trim() ?? '';

              if (text.isEmpty || text.length > 50) {
                return 'Nhập tên từ 1 đến 50 ký tự';
              }

              return null;
            },
            onSaved: (value) => enteredName = value!.trim(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                formKey.currentState!.save();
                Navigator.pop(dialogContext, enteredName);
              }
            },
            child: const Text('Lưu'),
          ),
        ],
      ),
    );

    if (name == null || !mounted) return;

    final repo = ref.read(expenseRepositoryProvider);

    await _perform(
      () async {
        if (category == null) {
          await repo.addCategory(name);
        } else {
          await repo.updateCategory(category.id, name);
        }
      },
      category == null ? 'Đã thêm danh mục' : 'Đã sửa danh mục',
    );
  }

  Future<void> _deleteCategory(ExpenseCategory category) async {
    if (_busy || category.isDefault) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Xóa danh mục ${category.name}?'),
        content: const Text(
          'Các khoản chi thuộc danh mục này sẽ chuyển sang Khác. '
          'Số tiền, ghi chú và ảnh vẫn được giữ nguyên.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final repo = ref.read(expenseRepositoryProvider);

    await _perform(
      () => repo.deleteCategory(category.id),
      'Đã xóa danh mục và chuyển khoản chi sang Khác',
    );
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(categoriesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản lý danh mục'),
        actions: [
          IconButton(
            tooltip: 'Thêm danh mục',
            onPressed: _busy ? null : () => _editCategory(),
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: Column(
        children: [
          if (_busy) const LinearProgressIndicator(),
          Expanded(
            child: categories.when(
              loading: () =>
                  const Center(child: CircularProgressIndicator()),
              error: (error, stack) => Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(friendlyError(error)),
                    TextButton(
                      onPressed: () => ref.invalidate(categoriesProvider),
                      child: const Text('Thử lại'),
                    ),
                  ],
                ),
              ),
              data: (list) => list.isEmpty
                  ? const Center(child: Text('Chưa có danh mục'))
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: list.length,
                      separatorBuilder: (_, __) =>
                          const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final category = list[index];

                        return ListTile(
                          leading: Icon(
                            category.icon,
                            color: category.color,
                          ),
                          title: Text(category.name),
                          subtitle: Text(
                            category.isDefault
                                ? 'Danh mục mặc định'
                                : 'Danh mục cá nhân',
                          ),
                          trailing: category.isDefault
                              ? const Icon(Icons.lock_outline, size: 20)
                              : Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      tooltip: 'Sửa danh mục',
                                      onPressed: _busy
                                          ? null
                                          : () => _editCategory(category),
                                      icon: const Icon(Icons.edit_outlined),
                                    ),
                                    IconButton(
                                      tooltip: 'Xóa danh mục',
                                      onPressed: _busy
                                          ? null
                                          : () => _deleteCategory(category),
                                      icon: const Icon(Icons.delete_outline),
                                    ),
                                  ],
                                ),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}