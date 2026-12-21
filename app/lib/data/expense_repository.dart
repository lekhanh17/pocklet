import 'package:flutter/painting.dart';

import '../models/budget.dart';
import '../models/calendar.dart';
import '../models/category.dart';
import '../models/expense.dart';
import '../models/income.dart';

/// Lop trung gian giua giao dien va nguon du lieu.
/// Hien tai dung MockExpenseRepository; khi API xong chi can viet
/// ApiExpenseRepository implements ExpenseRepository va doi mot dong
/// trong lib/providers/app_providers.dart.
abstract class ExpenseRepository {
  /// Xóa một ảnh, giữ nguyên khoản chi.
  Future<void> deletePhoto(int photoId);

  /// GET /api/categories
  Future<List<ExpenseCategory>> getCategories();
  Future<void> addCategory(String name);

  Future<void> updateCategory(int id, String name);

  Future<void> deleteCategory(int id);

  /// GET /api/expenses?from=yyyy-MM-dd&to=yyyy-MM-dd
  /// Tinh ca hai dau, ket qua moi nhat truoc.
  Future<List<Expense>> getExpenses({
    required DateTime from,
    required DateTime to,
  });

  /// GET /api/calendar?month=yyyy-MM
  Future<CalendarMonth> getCalendar(DateTime month);

  /// GET /api/budgets?month=yyyy-MM
  Future<BudgetOverview> getBudgets(DateTime month);

  /// PUT /api/budgets: dat muc tieu chi (ngan sach tong) cua thang (FR-16).
  /// Doi han muc thi dat lai trang thai da canh bao (BR-04).
  ///
  /// LUU Y ban API: PUT /api/budgets THAY TOAN BO ngan sach cua thang
  /// (`{month, items: [{categoryId, limitAmount}]}`, xem api/README.md).
  /// Phai GET /api/budgets truoc roi gui kem cac dong ngan sach danh muc dang co,
  /// neu chi gui dong tong (categoryId null) thi ngan sach danh muc (FR-17) bi xoa.
  Future<void> setMonthlyBudget(DateTime month, int limit);
  Future<void> setCategoryBudget(
    DateTime month,
    int categoryId,
    int limit,
  );

  /// POST /api/expenses
  /// Tra ve khoan chi vua tao va canh bao ngan sach (neu co).
  Future<ExpenseSaveResult> addExpense(ExpenseDraft draft);

  /// Sửa khoản chi theo ID.
  Future<ExpenseSaveResult> updateExpense(int id, ExpenseDraft draft);

  /// Xóa khoản chi theo ID.
  Future<void> deleteExpense(int id);

  /// POST /api/expenses/{id}/photos (multipart: file, isReceipt)
  /// filePath la anh DA NEN theo BR-05.
  Future<ExpensePhoto> uploadPhoto(
    int expenseId,
    String filePath, {
    bool isReceipt = false,
  });

  /// GET /api/incomes?from=yyyy-MM-dd&to=yyyy-MM-dd
  /// Khoan thu trong khoang ngay (tinh ca hai dau), moi nhat truoc.
  Future<List<Income>> getIncomes({
    required DateTime from,
    required DateTime to,
  });

  /// POST /api/incomes
  Future<Income> addIncome(IncomeDraft draft);

  /// PUT /api/incomes/{id}
  Future<Income> updateIncome(int id, IncomeDraft draft);

  /// DELETE /api/incomes/{id}
  Future<void> deleteIncome(int id);

  /// Nguon hien thi anh. Null thi giao dien ve khung soc thay the.
  /// Ban API: NetworkImage('$baseUrl/api/photos/$photoId',
  ///   headers: {'Authorization': 'Bearer $token'}).
  ImageProvider? photoImage(int photoId);
}