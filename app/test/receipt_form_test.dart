// FR-22: form dien san so doc tu hoa don, to nen vang, khong tu luu.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocklet/core/theme.dart';
import 'package:pocklet/data/receipt_scanner.dart';
import 'package:pocklet/features/expense_form/add_expense_screen.dart';
import 'package:pocklet/l10n/app_strings.dart';

/// Cac o dang to nen vang.
final _highlighted = find.byWidgetPredicate((widget) {
  final decoration = widget is Container ? widget.decoration : null;
  return decoration is BoxDecoration && decoration.color == AppColors.scanned;
});

Future<void> _openForm(WidgetTester tester, ReceiptScan scan) async {
  // Man hinh du cao de thay ca form lan ban phim so
  tester.view
    ..physicalSize = const Size(800, 1600)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ProviderScope(
    child: MaterialApp(
      theme: buildAppTheme(),
      home: AddExpenseScreen(receiptScan: scan),
    ),
  ));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Dien san so tien va ngay, sua so nao thi so do het vang',
      (tester) async {
    final now = DateTime.now();
    await _openForm(
      tester,
      ReceiptScan(
        photoPath: 'hoa-don.jpg',
        amount: 540000,
        date: DateTime(now.year, now.month, now.day - 1),
      ),
    );

    expect(find.text('540.000'), findsOneWidget);
    expect(find.textContaining(tr.yesterday), findsOneWidget);
    expect(find.text(tr.scanCheck), findsOneWidget);
    expect(_highlighted, findsNWidgets(2));
    // Chua chon danh muc thi chua luu duoc: OCR khong tu luu (BR-08)
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );

    await tester.tap(find.text('1'));
    await tester.pumpAndSettle();
    expect(find.text('5.400.001'), findsOneWidget);
    expect(_highlighted, findsOneWidget);
  });

  testWidgets('Khong doc ra thi so tien de trong va co loi nhac',
      (tester) async {
    await _openForm(tester, const ReceiptScan(photoPath: 'hoa-don.jpg'));

    expect(find.text(tr.scanNoTotal), findsOneWidget);
    expect(_highlighted, findsNothing);

    await tester.tap(find.text('5'));
    await tester.pumpAndSettle();
    expect(find.text(tr.scanNoTotal), findsNothing);
  });
}
