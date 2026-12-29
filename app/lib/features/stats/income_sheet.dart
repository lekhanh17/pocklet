import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/date_utils.dart';
import '../../core/errors.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../l10n/app_strings.dart';
import '../../models/income.dart';
import '../../providers/app_providers.dart';
import '../expense_form/amount_keypad.dart';

/// Sheet them khoan thu, hoac sua/xoa khi truyen [income].
/// Tra ve cau thong bao de man goi hien snackbar (null neu dong ma khong luu).
Future<String?> showIncomeSheet(
  BuildContext context, {
  Income? income,
  DateTime? month,
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: AppColors.parchment,
    builder: (_) => _IncomeSheet(income: income, month: month),
  );
}

class _IncomeSheet extends ConsumerStatefulWidget {
  const _IncomeSheet({this.income, this.month});

  final Income? income;

  /// Thang dang xem tren man Thong ke: xem thang cu thi mac dinh ngay cuoi thang do.
  final DateTime? month;

  @override
  ConsumerState<_IncomeSheet> createState() => _IncomeSheetState();
}

class _IncomeSheetState extends ConsumerState<_IncomeSheet> {
  late String _digits = widget.income?.amount.toString() ?? '';
  late String _source = widget.income?.source ?? incomeSources.first;
  late DateTime _receivedAt = widget.income?.receivedAt ?? _defaultDate();
  late final _note = TextEditingController(text: widget.income?.note ?? '');
  bool _saving = false;

  /// Loi luu/xoa lan truoc, hien ngay tren nut Luu: snackbar se nam duoi sheet, khong ai thay.
  String? _error;

  bool get _editing => widget.income != null;

  int get _amount => _digits.isEmpty ? 0 : int.parse(_digits);

  DateTime _defaultDate() {
    final now = DateTime.now();
    final m = widget.month;
    if (m == null || (m.year == now.year && m.month == now.month)) return now;
    // Thang cu: ngay cuoi thang, 12:00
    return DateTime(m.year, m.month + 1, 0, 12);
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _onKey(String key) {
    final next = applyKeypadKey(_digits, key);
    if (next == null) {
      HapticFeedback.heavyImpact();
      return;
    }
    setState(() => _digits = next);
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _receivedAt.isAfter(now) ? now : _receivedAt,
      firstDate: firstPickable(_receivedAt, DateTime(now.year - 1)),
      lastDate: now,
    );
    if (date == null || !mounted) return;
    var picked = DateTime(
        date.year, date.month, date.day, _receivedAt.hour, _receivedAt.minute);
    if (picked.isAfter(now)) picked = now;
    setState(() => _receivedAt = picked);
  }

  Future<void> _save() async {
    if (_amount <= 0 || _saving) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final draft = IncomeDraft(
      amount: _amount,
      receivedAt: _receivedAt,
      source: _source,
      note: _note.text.trim().isEmpty ? null : _note.text.trim(),
    );
    try {
      final repo = ref.read(expenseRepositoryProvider);
      final id = widget.income?.id;
      if (id == null) {
        await repo.addIncome(draft);
      } else {
        await repo.updateIncome(id, draft);
      }
      if (!mounted) return;
      ref.invalidate(monthIncomesProvider);
      Navigator.of(context)
          .pop(_editing ? tr.incomeEdited : tr.incomeAdded(formatVnd(_amount)));
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = tr.saveIncomeFailed(friendlyError(e));
      });
    }
  }

  Future<void> _delete() async {
    final income = widget.income;
    if (income == null || _saving) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(tr.deleteIncomeTitle),
        content: Text(
            '${incomeSourceLabel(income.source)} · ${formatVnd(income.amount)}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(tr.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(tr.delete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref.read(expenseRepositoryProvider).deleteIncome(income.id);
      if (!mounted) return;
      ref.invalidate(monthIncomesProvider);
      Navigator.of(context).pop(tr.incomeDeleted);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = tr.deleteIncomeFailed(friendlyError(e));
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      // Ban phim he thong (khi go ghi chu) day sheet len
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    _editing ? tr.editIncome : tr.addIncome,
                    textAlign: TextAlign.center,
                    style: AppText.tagline,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      textDirection: amountRowDirection,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          '+${formatGrouped(_amount)}',
                          style: AppText.displayLg.copyWith(
                            color: _amount == 0
                                ? AppColors.inkMuted48
                                : AppColors.primary,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text('₫',
                            style: AppText.tagline
                                .copyWith(color: AppColors.inkMuted48)),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(tr.incomeSource, style: AppText.captionStrong),
                  const SizedBox(height: AppSpacing.xs),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: [
                      for (final source in incomeSources)
                        ChoiceChip(
                          label: Text(incomeSourceLabel(source)),
                          selected: _source == source,
                          onSelected: _saving
                              ? null
                              : (_) => setState(() => _source = source),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.event_outlined),
                    title: Text(tr.receivedDate),
                    trailing: Text(formatFullDay(_receivedAt),
                        style: AppText.captionStrong),
                    onTap: _saving ? null : _pickDate,
                  ),
                  TextField(
                    controller: _note,
                    maxLength: 200,
                    enabled: !_saving,
                    decoration: InputDecoration(
                      labelText: tr.noteOptional,
                      prefixIcon: Icon(Icons.edit_note),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  if (_error case final error?) ...[
                    Text(
                      error,
                      textAlign: TextAlign.center,
                      style: AppText.caption.copyWith(color: AppColors.danger),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                  Row(
                    children: [
                      if (_editing) ...[
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _saving ? null : _delete,
                            style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.danger),
                            icon: const Icon(Icons.delete_outline),
                            label: Text(tr.delete),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                      ],
                      Expanded(
                        flex: 2,
                        child: FilledButton(
                          onPressed: _amount > 0 && !_saving ? _save : null,
                          child: Text(_saving ? tr.saving : tr.saveIncome),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          AmountKeypad(onKey: _saving ? (_) {} : _onKey),
        ],
      ),
    );
  }
}
