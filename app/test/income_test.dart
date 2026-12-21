import 'package:flutter_test/flutter_test.dart';
import 'package:pocklet/data/mock_expense_repository.dart';
import 'package:pocklet/features/stats/stats_screen.dart';
import 'package:pocklet/models/income.dart';

void main() {
  final now = DateTime(2026, 12, 21, 16, 0);

  test('Du lieu mau chi co khoan thu da toi ngay (luong 5, lam them 20)', () async {
    final repo = MockExpenseRepository(clock: () => now);
    final dec = await repo.getIncomes(
        from: DateTime(2026, 12, 1), to: DateTime(2026, 12, 31));
    expect(dec.map((i) => i.source), ['Làm thêm', 'Lương']);

    // Hom nay la 21/12: chua toi ngay 5 cua thang sau nen thang 1 chua co gi
    final jan = await repo.getIncomes(
        from: DateTime(2027, 1, 1), to: DateTime(2027, 1, 31));
    expect(jan, isEmpty);
  });

  test('Them, sua, xoa khoan thu', () async {
    final repo = MockExpenseRepository(clock: () => now);
    final added = await repo.addIncome(IncomeDraft(
      amount: 500000,
      receivedAt: DateTime(2026, 12, 10, 8),
      source: 'Thưởng',
      note: '  Thưởng dự án  ',
    ));
    expect(added.note, 'Thưởng dự án');

    final updated = await repo.updateIncome(
      added.id,
      IncomeDraft(
          amount: 700000, receivedAt: added.receivedAt, source: 'Thưởng'),
    );
    expect(updated.amount, 700000);

    var list = await repo.getIncomes(
        from: DateTime(2026, 12, 10), to: DateTime(2026, 12, 10));
    expect(list.single.amount, 700000);

    await repo.deleteIncome(added.id);
    list = await repo.getIncomes(
        from: DateTime(2026, 12, 10), to: DateTime(2026, 12, 10));
    expect(list, isEmpty);
  });

  test('Khoan thu sai bi chan truoc khi luu', () async {
    final repo = MockExpenseRepository(clock: () => now);
    await expectLater(
      repo.addIncome(IncomeDraft(
          amount: 0, receivedAt: DateTime(2026, 12, 1), source: 'Lương')),
      throwsArgumentError,
    );
    await expectLater(
      repo.addIncome(IncomeDraft(
          amount: 1000, receivedAt: DateTime(2026, 12, 22), source: 'Lương')),
      throwsArgumentError,
    );
    await expectLater(
      repo.addIncome(IncomeDraft(
          amount: 1000, receivedAt: DateTime(2026, 12, 1), source: '  ')),
      throwsArgumentError,
    );
  });

  test('Gom chi theo ngay cho bieu do cot', () {
    final totals = dailyTotalsOf(DateTime(2026, 2), [
      (at: DateTime(2026, 2, 1, 8), amount: 30000),
      (at: DateTime(2026, 2, 1, 20), amount: 20000),
      (at: DateTime(2026, 2, 28, 9), amount: 15000),
      (at: DateTime(2026, 3, 1, 9), amount: 99999), // khac thang: bo qua
    ]);
    expect(totals, hasLength(28));
    expect(totals.first, 50000);
    expect(totals.last, 15000);
    expect(totals.fold<int>(0, (a, b) => a + b), 65000);
  });

  test('Con lai = thu - chi, am khi chi qua so thu', () {
    MonthlyStats stats(int spent) => MonthlyStats(
          total: spent,
          previousTotal: 0,
          count: 1,
          byCategory: const {},
          categories: const {},
          dailyTotals: const [],
          incomes: [
            Income(
                id: 1,
                amount: 8000000,
                receivedAt: DateTime(2026, 12, 5),
                source: 'Lương'),
          ],
        );
    expect(stats(5000000).balance, 3000000);
    expect(stats(9000000).balance, -1000000);
  });
}