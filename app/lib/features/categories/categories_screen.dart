import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/errors.dart';
import '../../l10n/app_strings.dart';
import '../../models/category.dart';
import '../../providers/app_providers.dart';

class CategoriesScreen extends ConsumerStatefulWidget {
  const CategoriesScreen({super.key});

  @override
  ConsumerState<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends ConsumerState<CategoriesScreen> {
  bool _busy = false;

  void _showMessage(String message) {
    // Bỏ thông báo cũ, nếu không câu báo lỗi phải xếp hàng sau "Đã thêm danh mục".
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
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
          category == null ? tr.addCategory : tr.editCategory,
        ),
        content: Form(
          key: formKey,
          child: TextFormField(
            initialValue: category?.name ?? '',
            autofocus: true,
            maxLength: 50,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: tr.categoryName,
              border: OutlineInputBorder(),
            ),
            validator: (value) {
              final text = value?.trim() ?? '';

              if (text.isEmpty || text.length > 50) {
                return tr.enterCategoryName;
              }

              return null;
            },
            onSaved: (value) => enteredName = value!.trim(),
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
                Navigator.pop(dialogContext, enteredName);
              }
            },
            child: Text(tr.save),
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
      category == null ? tr.categoryAdded : tr.categoryEdited,
    );
  }

  Future<void> _deleteCategory(ExpenseCategory category) async {
    if (_busy || category.isDefault) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(tr.deleteCategoryTitle(category.name)),
        content: Text(
          tr.deleteCategoryMessage,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(tr.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(tr.delete),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final repo = ref.read(expenseRepositoryProvider);

    await _perform(
      () => repo.deleteCategory(category.id),
      tr.categoryDeleted,
    );
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(categoriesProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(tr.manageCategories),
        actions: [
          IconButton(
            tooltip: tr.addCategory,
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
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(friendlyError(error)),
                    TextButton(
                      onPressed: () => ref.invalidate(categoriesProvider),
                      child: Text(tr.retry),
                    ),
                  ],
                ),
              ),
              data: (list) => list.isEmpty
                  ? Center(child: Text(tr.noCategories))
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: list.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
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
                                ? tr.defaultCategoryLabel
                                : tr.personalCategoryLabel,
                          ),
                          trailing: category.isDefault
                              ? const Icon(Icons.lock_outline, size: 20)
                              : Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      tooltip: tr.editCategory,
                                      onPressed: _busy
                                          ? null
                                          : () => _editCategory(category),
                                      icon: const Icon(Icons.edit_outlined),
                                    ),
                                    IconButton(
                                      tooltip: tr.deleteCategory,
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
