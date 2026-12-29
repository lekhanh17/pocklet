import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import '../core/errors.dart';
import '../l10n/app_strings.dart';
import '../models/budget.dart';
import '../models/calendar.dart';
import '../models/category.dart';
import '../models/expense.dart';
import '../models/income.dart';
import 'api_client.dart';
import 'expense_repository.dart';

/// Du lieu chi tieu that qua API (xem bang endpoint trong api/README.md).
class ApiExpenseRepository implements ExpenseRepository {
  ApiExpenseRepository(this._api);

  final ApiClient _api;

  /// Bieu tuong va mau mac dinh cho danh muc tu tao (giong ban mau).
  static const _customIcon = 'more_horiz';
  static const _customColor = '#78716C';

  /// Danh muc lay lan gan nhat, dung khi doi ten (PUT can gui ca icon va mau).
  final Map<int, ExpenseCategory> _categoryCache = {};

  static String _two(int n) => n.toString().padLeft(2, '0');

  /// yyyy-MM-dd
  static String _day(DateTime d) => '${d.year}-${_two(d.month)}-${_two(d.day)}';

  /// yyyy-MM
  static String _month(DateTime d) => '${d.year}-${_two(d.month)}';

  // ---------------------------------------------------------------------------
  // Danh muc (FR-05, FR-06)
  // ---------------------------------------------------------------------------

  @override
  Future<List<ExpenseCategory>> getCategories() async {
    final list = await _api.get('/api/categories') as List<dynamic>;
    final categories = list
        .map((c) => ExpenseCategory.fromJson(c as Map<String, dynamic>))
        .toList();
    _categoryCache
      ..clear()
      ..addEntries(categories.map((c) => MapEntry(c.id, c)));
    return categories;
  }

  @override
  Future<void> addCategory(String name) async {
    await _api.post('/api/categories', {
      'name': _validateCategoryName(name),
      'icon': _customIcon,
      'color': _customColor,
    });
  }

  @override
  Future<void> updateCategory(int id, String name) async {
    if (!_categoryCache.containsKey(id)) await getCategories();
    final current = _categoryCache[id];
    await _api.put('/api/categories/$id', {
      'name': _validateCategoryName(name),
      'icon': current?.iconName ?? _customIcon,
      'color': current?.colorHex ?? _customColor,
    });
  }

  /// Khoan chi cua danh muc bi xoa duoc server chuyen sang "Khác".
  @override
  Future<void> deleteCategory(int id) => _api.delete('/api/categories/$id');

  String _validateCategoryName(String name) {
    final cleaned = name.trim();
    if (cleaned.isEmpty || cleaned.length > 50) {
      throw ArgumentError(tr.categoryNameLength);
    }
    return cleaned;
  }

  // ---------------------------------------------------------------------------
  // Khoan chi (FR-07 den FR-09, FR-23)
  // ---------------------------------------------------------------------------

  /// Lay het cac trang (moi trang toi da 100 khoan), moi nhat truoc.
  @override
  Future<List<Expense>> getExpenses({
    required DateTime from,
    required DateTime to,
  }) async {
    const pageSize = 100;
    final result = <Expense>[];
    var page = 1;
    while (true) {
      final json = await _api.get('/api/expenses', query: {
        'from': _day(from),
        'to': _day(to),
        'page': page,
        'pageSize': pageSize,
      }) as Map<String, dynamic>;
      final items = (json['items'] as List<dynamic>)
          .map((e) => Expense.fromJson(e as Map<String, dynamic>))
          .toList();
      result.addAll(items);
      final totalCount = (json['totalCount'] as num).toInt();
      if (result.length >= totalCount || items.isEmpty) break;
      page++;
    }
    return result;
  }

  /// Khoan chi gui di ma khong nhan duoc tra loi (mat mang, cho qua 20 giay).
  /// Server co the da luu roi, nen lan bam Luu sau phai hoi lai truoc khi gui.
  ({Map<String, dynamic> body, DateTime sentAt})? _unanswered;

  @override
  Future<ExpenseSaveResult> addExpense(ExpenseDraft draft) async {
    _validateDraft(draft);
    final body = draft.toJson();
    final previous = _unanswered;
    final retrying = previous != null && mapEquals(previous.body, body);
    if (retrying) {
      final saved = await _findSaved(draft, previous.sentAt);
      if (saved != null) {
        _unanswered = null;
        return ExpenseSaveResult(expense: saved);
      }
    }

    final sentAt = retrying ? previous.sentAt : DateTime.now();
    try {
      final json =
          await _api.post('/api/expenses', body) as Map<String, dynamic>;
      _unanswered = null;
      return ExpenseSaveResult.fromJson(json);
    } on ApiException catch (e) {
      _unanswered =
          e.statusCode == null ? (body: body, sentAt: sentAt) : null;
      rethrow;
    }
  }

  /// Khoan chi giong het [draft] da co tren server, tao tu luc gui lan dau.
  Future<Expense?> _findSaved(ExpenseDraft draft, DateTime sentAt) async {
    final json = await _api.get('/api/expenses', query: {
      'from': _day(draft.spentAt),
      'to': _day(draft.spentAt),
      'categoryId': draft.categoryId,
      'min': draft.amount,
      'max': draft.amount,
      'pageSize': 100,
    }) as Map<String, dynamic>;
    // Dong ho may chu va dien thoai co the lech nhau vai phut
    final earliest = sentAt.subtract(const Duration(minutes: 5));
    for (final item in (json['items'] as List<dynamic>)) {
      final data = item as Map<String, dynamic>;
      final expense = Expense.fromJson(data);
      if (isoWithOffset(expense.spentAt) == isoWithOffset(draft.spentAt) &&
          expense.note == draft.note &&
          DateTime.parse(data['createdAt'] as String).isAfter(earliest)) {
        return expense;
      }
    }
    return null;
  }

  @override
  Future<ExpenseSaveResult> updateExpense(int id, ExpenseDraft draft) async {
    _validateDraft(draft);
    final json = await _api.put('/api/expenses/$id', draft.toJson())
        as Map<String, dynamic>;
    return ExpenseSaveResult.fromJson(json);
  }

  /// Server xoa luon anh cua khoan chi.
  @override
  Future<void> deleteExpense(int id) => _api.delete('/api/expenses/$id');

  /// Kiem tra truoc o app (BR-01, BR-02) de khoi goi mang khi da biet sai.
  void _validateDraft(ExpenseDraft draft) {
    if (draft.amount < 1 || draft.amount > maxExpenseAmount) {
      throw ArgumentError(tr.amountRange);
    }
    // Cho lech 1 phut vi dong ho dien thoai va may chu co the khac nhau.
    if (draft.spentAt.isAfter(DateTime.now().add(const Duration(minutes: 1)))) {
      throw ArgumentError(tr.futureTime);
    }
  }

  // ---------------------------------------------------------------------------
  // Anh (FR-10 den FR-12)
  // ---------------------------------------------------------------------------

  /// POST /api/expenses/{id}/photos (multipart: file, isReceipt).
  /// Server tra 409 khi da du 5 anh, 413 khi anh qua 2 MB, 415 khi khong phai JPEG/PNG.
  @override
  Future<ExpensePhoto> uploadPhoto(
    int expenseId,
    String filePath, {
    bool isReceipt = false,
  }) async {
    final json = await _api.upload(
      '/api/expenses/$expenseId/photos',
      filePath: filePath,
      fields: {'isReceipt': isReceipt ? 'true' : 'false'},
    ) as Map<String, dynamic>;
    return ExpensePhoto.fromJson(json);
  }

  @override
  Future<void> deletePhoto(int photoId) => _api.delete('/api/photos/$photoId');

  /// GET /api/photos/{id} can token nen gui kem header.
  @override
  ImageProvider? photoImage(int photoId) {
    final token = _api.token;
    if (token == null) return null;
    return NetworkImage(
      '${_api.baseUrl}/api/photos/$photoId',
      headers: {'Authorization': 'Bearer $token'},
    );
  }

  // ---------------------------------------------------------------------------
  // Khoan thu
  // ---------------------------------------------------------------------------

  @override
  Future<List<Income>> getIncomes({
    required DateTime from,
    required DateTime to,
  }) async {
    final json = await _api.get('/api/incomes', query: {
      'from': _day(from),
      'to': _day(to),
    }) as Map<String, dynamic>;
    return (json['items'] as List<dynamic>)
        .map((i) => Income.fromJson(i as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<Income> addIncome(IncomeDraft draft) async {
    validateIncomeDraft(draft, DateTime.now());
    final json =
        await _api.post('/api/incomes', draft.toJson()) as Map<String, dynamic>;
    return Income.fromJson(json);
  }

  @override
  Future<Income> updateIncome(int id, IncomeDraft draft) async {
    validateIncomeDraft(draft, DateTime.now());
    final json = await _api.put('/api/incomes/$id', draft.toJson())
        as Map<String, dynamic>;
    return Income.fromJson(json);
  }

  @override
  Future<void> deleteIncome(int id) => _api.delete('/api/incomes/$id');

  // ---------------------------------------------------------------------------
  // Lich, ngan sach (FR-13 den FR-18)
  // ---------------------------------------------------------------------------

  @override
  Future<CalendarMonth> getCalendar(DateTime month) async {
    final json = await _api.get('/api/calendar', query: {'month': _month(month)})
        as Map<String, dynamic>;
    return CalendarMonth.fromJson(json);
  }

  @override
  Future<BudgetOverview> getBudgets(DateTime month) async {
    final json = await _api.get('/api/budgets', query: {'month': _month(month)})
        as Map<String, dynamic>;
    return BudgetOverview.fromJson(json);
  }

  /// PUT /api/budgets THAY TOAN BO ngan sach cua thang, nen lay ngan sach
  /// dang co roi gui kem, chi doi dong tong (categoryId null).
  @override
  Future<void> setMonthlyBudget(DateTime month, int limit) async {
    if (limit <= 0) throw ArgumentError(tr.goalPositive);
    _checkLimit(limit);
    final current = await getBudgets(month);
    await _putBudgets(month, [
      _item(null, limit),
      for (final c in current.categories) _item(c.categoryId, c.limit),
    ]);
  }

  /// Giu ngan sach tong va cac danh muc khac, chi doi han muc cua [categoryId].
  @override
  Future<void> setCategoryBudget(
    DateTime month,
    int categoryId,
    int limit,
  ) async {
    _checkLimit(limit);
    final current = await getBudgets(month);
    final total = current.total;
    await _putBudgets(month, [
      if (total != null) _item(null, total.limit),
      for (final c in current.categories)
        if (c.categoryId != categoryId) _item(c.categoryId, c.limit),
      _item(categoryId, limit),
    ]);
  }

  void _checkLimit(int limit) {
    if (limit < 1 || limit > maxExpenseAmount) {
      throw ArgumentError(tr.limitRange);
    }
  }

  Map<String, Object?> _item(int? categoryId, int limit) =>
      {'categoryId': categoryId, 'limitAmount': limit};

  Future<void> _putBudgets(DateTime month, List<Map<String, Object?>> items) =>
      _api.put('/api/budgets', {'month': _month(month), 'items': items});
}