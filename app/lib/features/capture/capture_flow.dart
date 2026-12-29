import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/expense.dart';
import '../../providers/app_providers.dart';
import '../expense_form/expense_saved.dart';
import 'capture_screen.dart';

/// Luong ghi khoan chi (dac ta muc 4.1): mo Camera -> form -> luu.
/// Luu xong thi bao ket qua va canh bao ngan sach ngay (FR-18).
Future<void> startCaptureFlow(BuildContext context, WidgetRef ref) async {
  final result = await Navigator.of(context).push<ExpenseSaveResult>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => const CaptureScreen(),
    ),
  );
  if (result == null || !context.mounted) return;
  showExpenseSaved(
    ScaffoldMessenger.of(context),
    ref.read(categoriesProvider).valueOrNull,
    result,
  );
}
