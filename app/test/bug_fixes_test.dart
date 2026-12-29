// Moi test o day ung voi mot loi da gap khi ra soat ngay 29/12/2026,
// de sua cho khac khong lam loi do quay lai.

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pocklet/app.dart';
import 'package:pocklet/core/errors.dart';
import 'package:pocklet/data/api_client.dart';
import 'package:pocklet/data/api_expense_repository.dart';
import 'package:pocklet/data/auth_repository.dart';
import 'package:pocklet/data/mock_expense_repository.dart';
import 'package:pocklet/features/account/account_screen.dart';
import 'package:pocklet/features/account/login_screen.dart';
import 'package:pocklet/features/budgets/budgets_screen.dart';
import 'package:pocklet/features/expense_form/add_expense_screen.dart';
import 'package:pocklet/features/search/search_screen.dart';
import 'package:pocklet/features/stats/income_sheet.dart';
import 'package:pocklet/features/stats/stats_screen.dart';
import 'package:pocklet/features/today/budget_goal_sheet.dart';
import 'package:pocklet/features/today/today_screen.dart';
import 'package:pocklet/l10n/app_strings.dart';
import 'package:pocklet/models/budget.dart';
import 'package:pocklet/models/calendar.dart';
import 'package:pocklet/models/category.dart';
import 'package:pocklet/models/expense.dart';
import 'package:pocklet/models/income.dart';
import 'package:pocklet/providers/app_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Tai khoan moi, dung mot khoan chi 45.000 ₫ (Ăn uống) hom nay. [offline] gia lap mat mang.
class _Repo extends MockExpenseRepository {
  bool offline = false;
  final Map<int, int> limits = {};
  int? total;
  List<Expense> expenses = [
    Expense(
      id: 1,
      categoryId: 1,
      amount: 45000,
      spentAt: DateTime.now().subtract(const Duration(minutes: 1)),
      note: 'Phở',
    ),
  ];

  T _online<T>(T value) =>
      offline ? throw const ApiException('mat mang') : value;

  int _spent(int? categoryId) => expenses
      .where((e) => categoryId == null || e.categoryId == categoryId)
      .fold(0, (sum, e) => sum + e.amount);

  @override
  Future<List<ExpenseCategory>> getCategories() async =>
      _online(MockExpenseRepository.defaultCategories);

  @override
  Future<List<Expense>> getExpenses({
    required DateTime from,
    required DateTime to,
  }) async =>
      _online([...expenses]);

  @override
  Future<CalendarMonth> getCalendar(DateTime month) async =>
      _online(CalendarMonth(month: month, total: _spent(null), days: const []));

  @override
  Future<List<Income>> getIncomes({
    required DateTime from,
    required DateTime to,
  }) async =>
      _online(const []);

  @override
  Future<BudgetOverview> getBudgets(DateTime month) async {
    final limit = total;
    return _online(BudgetOverview(
      month: month,
      total:
          limit == null ? null : BudgetLine(limit: limit, spent: _spent(null)),
      categories: [
        for (final e in limits.entries)
          BudgetLine(categoryId: e.key, limit: e.value, spent: _spent(e.key)),
      ],
    ));
  }

  @override
  Future<void> setMonthlyBudget(DateTime month, int limit) async =>
      total = _online(limit);

  @override
  Future<void> setCategoryBudget(
          DateTime month, int categoryId, int limit) async =>
      limits[categoryId] = _online(limit);

  @override
  Future<Income> addIncome(IncomeDraft draft) async =>
      _online(throw const ApiException('mat mang'));

  @override
  Future<ExpenseSaveResult> updateExpense(int id, ExpenseDraft draft) async {
    final saved = _online(Expense(
      id: id,
      categoryId: draft.categoryId,
      amount: draft.amount,
      spentAt: draft.spentAt,
      note: draft.note,
    ));
    expenses = [saved];
    return ExpenseSaveResult(expense: saved, budgetAlerts: const [
      BudgetAlert(categoryId: 1, level: BudgetLevel.warning, percent: 95),
    ]);
  }
}

void main() {
  setUp(() {
    setAppLanguage(AppLanguage.vi);
    SharedPreferences.setMockInitialValues({'pet_kind': 'pig'});
  });

  /// Rong hon dien thoai that: font cua flutter_test co chu nao cung vuong,
  /// rong gap doi Nunito nen man 412 se bao tran chu nham.
  void phone(WidgetTester tester) {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(900, 1200);
    addTearDown(tester.view.reset);
  }

  /// Pet "tho" mai nen khong dung pumpAndSettle.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> open(WidgetTester tester, _Repo repo, Widget screen) async {
    phone(tester);
    await tester.pumpWidget(ProviderScope(
      overrides: [expenseRepositoryProvider.overrideWithValue(repo)],
      child: MaterialApp(home: Scaffold(body: screen)),
    ));
    await settle(tester);
  }

  group('Mat mang roi co lai', () {
    testWidgets('khong noi nham la chua dat muc tieu', (tester) async {
      final repo = _Repo()
        ..total = 3000000
        ..offline = true;
      await open(tester, repo, const TodayScreen());

      expect(find.text(tr.tapToSetGoal), findsNothing);
      expect(find.text(tr.speechUnknown), findsNothing);
      expect(find.text(tr.tapToRetry), findsOneWidget);
    });

    testWidgets('Thu lai o Hom nay tai lai ca muc tieu va ten danh muc',
        (tester) async {
      final repo = _Repo()
        ..total = 3000000
        ..offline = true;
      await open(tester, repo, const TodayScreen());
      // Cac tab khac da hoi danh muc luc mat mang, provider giu lai loi nay
      final container =
          ProviderScope.containerOf(tester.element(find.byType(TodayScreen)));
      await expectLater(
          container.read(categoriesProvider.future), throwsA(anything));

      repo.offline = false;
      await tester.tap(find.text(tr.retry));
      await settle(tester);

      expect(find.text(tr.goalLine('3.000.000 ₫')), findsOneWidget);
      expect(find.textContaining('${tr.catFood} · '), findsOneWidget);
      expect(find.textContaining('${tr.other} · '), findsNothing);
    });

    testWidgets('nut Thu lai o Thong ke lay lai du lieu', (tester) async {
      final repo = _Repo()..offline = true;
      await open(tester, repo, const StatsScreen());
      expect(find.text(tr.retry), findsOneWidget);

      repo.offline = false;
      await tester.tap(find.text(tr.retry));
      await settle(tester);

      expect(find.text(tr.retry), findsNothing);
      expect(find.text('45.000 ₫'), findsWidgets);
    });

    testWidgets('keo de lam moi luc mat mang khong nem loi ra ngoai',
        (tester) async {
      final repo = _Repo();
      await open(tester, repo, const TodayScreen());

      repo.offline = true;
      await tester.fling(
          find.byType(ListView).first, const Offset(0, 400), 900);
      await settle(tester);
      await settle(tester);

      expect(tester.takeException(), isNull);
      expect(find.byType(RefreshProgressIndicator), findsNothing);
    });
  });

  group('Ngan sach (FR-17, BR-04)', () {
    testWidgets('dat duoc han muc cho danh muc chua co', (tester) async {
      final repo = _Repo();
      await open(tester, repo, const BudgetsScreen());

      await tester.tap(find.text(tr.addLimit));
      await settle(tester);
      await tester.tap(find.text(tr.catFood));
      await settle(tester);
      await tester.enterText(find.byType(TextFormField), '50000');
      await tester.tap(find.text(tr.save));
      await settle(tester);

      expect(repo.limits, {1: 50000});
      expect(find.textContaining(tr.usedPercent(90)), findsOneWidget);
    });

    test('phan tram giong API: 290.000 / 1.000.000 la 29%', () {
      expect(const BudgetLine(limit: 1000000, spent: 290000).percent, 29);
      expect(const BudgetLine(limit: 500000, spent: 565000).percent, 113);
      expect(const BudgetLine(limit: 0, spent: 1000).percent, 0);
    });
  });

  group('Bao ket qua luu', () {
    testWidgets('sua khoan chi cham nguong thi hien canh bao (FR-18)',
        (tester) async {
      final repo = _Repo();
      await open(tester, repo, SearchScreen(month: DateTime.now()));

      await tester.tap(find.text('Phở'));
      await settle(tester);
      expect(find.byType(AddExpenseScreen), findsOneWidget);
      await tester.tap(find.text(tr.save));
      await settle(tester);

      expect(find.byType(AddExpenseScreen), findsNothing);
      expect(find.textContaining(tr.alertNear(tr.catFood, 95)), findsOneWidget);
    });

    testWidgets('luu muc tieu loi thi bao ngay trong sheet', (tester) async {
      final repo = _Repo();
      await open(
        tester,
        repo,
        Builder(
          builder: (context) => TextButton(
            onPressed: () =>
                showBudgetGoalSheet(context, month: DateTime(2026, 12)),
            child: const Text('mo'),
          ),
        ),
      );
      await tester.tap(find.text('mo'));
      await settle(tester);
      await tester.tap(find.text('3tr'));
      await tester.pump();

      repo.offline = true;
      await tester.tap(find.text(tr.saveGoal));
      await settle(tester);

      // Snackbar nam duoi sheet, khong tinh
      expect(find.byType(SnackBar), findsNothing);
      expect(find.text(tr.saveGoalFailed('mat mang')), findsOneWidget);
      expect(repo.total, isNull);
    });

    testWidgets('luu khoan thu loi thi bao ngay trong sheet', (tester) async {
      await open(
        tester,
        _Repo(),
        Builder(
          builder: (context) => TextButton(
            onPressed: () => showIncomeSheet(context),
            child: const Text('mo'),
          ),
        ),
      );
      await tester.tap(find.text('mo'));
      await settle(tester);
      await tester.tap(find.text('5'));
      await tester.pump();
      await tester.tap(find.text(tr.saveIncome));
      await settle(tester);

      expect(find.byType(SnackBar), findsNothing);
      expect(find.text(tr.saveIncomeFailed('mat mang')), findsOneWidget);
    });
  });

  testWidgets('them khoan thu cho thang cach day 2 nam van mo duoc chon ngay',
      (tester) async {
    final old = DateTime(DateTime.now().year - 2, 12);
    await open(
      tester,
      _Repo(),
      Builder(
        builder: (context) => TextButton(
          onPressed: () => showIncomeSheet(context, month: old),
          child: const Text('mo'),
        ),
      ),
    );
    await tester.tap(find.text('mo'));
    await settle(tester);
    await tester.tap(find.text(tr.receivedDate));
    await settle(tester);

    expect(tester.takeException(), isNull);
    expect(find.byType(DatePickerDialog), findsOneWidget);
  });

  group('Phien dang nhap', () {
    Future<ProviderContainer> openApp(
        WidgetTester tester, AuthRepository auth) async {
      phone(tester);
      await tester.pumpWidget(ProviderScope(
        overrides: [
          expenseRepositoryProvider.overrideWithValue(_Repo()),
          authRepositoryProvider.overrideWithValue(auth),
          signedInProvider.overrideWith((ref) => true),
        ],
        child: const PockletApp(),
      ));
      await settle(tester);
      return ProviderScope.containerOf(tester.element(find.byType(PockletApp)));
    }

    testWidgets('het han khi dang mo man con thi ve Dang nhap', (tester) async {
      final container = await openApp(tester, _Auth('Khánh Lê'));
      await tester.tap(find.bySemanticsLabel(RegExp('^${tr.account}')).first);
      await settle(tester);
      expect(find.byType(AccountScreen), findsOneWidget);

      // Giong onUnauthorized trong main.dart
      container.read(sessionExpiredProvider.notifier).state = true;
      container.read(signedInProvider.notifier).state = false;
      await settle(tester);

      expect(find.byType(AccountScreen), findsNothing);
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.text(tr.sessionExpired), findsOneWidget);
    });

    testWidgets('tu dang xuat thi khong bao het phien', (tester) async {
      final container = await openApp(tester, _Auth('Khánh Lê'));
      container.read(signedInProvider.notifier).state = false;
      await settle(tester);

      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.text(tr.sessionExpired), findsNothing);
    });

    testWidgets('ten dai hon 50 ky tu van dang nhap duoc, Lich ve thang nay',
        (tester) async {
      final container = await openApp(tester, _Auth('N' * 60));
      container.read(visibleMonthProvider.notifier).show(DateTime(2020, 5));
      container.read(signedInProvider.notifier).state = false;
      await settle(tester);

      await tester.enterText(find.byType(TextFormField).at(0), 'a@b.vn');
      await tester.enterText(find.byType(TextFormField).at(1), 'Matkhau123');
      await tester.tap(find.widgetWithText(FilledButton, tr.login));
      await settle(tester);

      expect(find.byType(LoginScreen), findsNothing);
      expect(container.read(currentUserNameProvider), 'N' * 60);
      final now = DateTime.now();
      expect(
          container.read(visibleMonthProvider), DateTime(now.year, now.month));
    });
  });

  group('Khong nhan duoc tra loi cua POST /api/expenses', () {
    final draft = ExpenseDraft(
      categoryId: 1,
      amount: 45000,
      spentAt: DateTime.now().subtract(const Duration(minutes: 1)),
      note: 'Phở',
    );
    late List<Map<String, dynamic>> database;
    late bool loseReply;
    late bool reachServer;
    late ApiExpenseRepository repo;

    setUp(() async {
      database = [];
      loseReply = false;
      reachServer = true;
      final prefs = await SharedPreferences.getInstance();
      repo = ApiExpenseRepository(ApiClient(
        baseUrl: 'http://api',
        prefs: prefs,
        httpClient: MockClient((req) async {
          if (!reachServer) throw http.ClientException('mat mang');
          Object body;
          if (req.method == 'POST') {
            final item = {
              ...jsonDecode(req.body) as Map<String, dynamic>,
              'id': database.length + 1,
              'photos': <Object>[],
              'createdAt': DateTime.now().toUtc().toIso8601String(),
            };
            database.add(item);
            if (loseReply) throw http.ClientException('mat tra loi');
            body = item;
          } else {
            body = {'items': database, 'totalCount': database.length};
          }
          return http.Response.bytes(utf8.encode(jsonEncode(body)), 200);
        }),
      ));
    });

    test('server da luu roi thi bam Luu lai khong tao them', () async {
      loseReply = true;
      await expectLater(repo.addExpense(draft), throwsA(isA<ApiException>()));
      loseReply = false;

      final result = await repo.addExpense(draft);
      expect(result.expense.id, 1);
      expect(database, hasLength(1));

      // Lan sau nhap khoan giong het thi van la khoan moi
      await repo.addExpense(draft);
      expect(database, hasLength(2));
    });

    test('server chua nhan duoc thi bam Luu lai van luu', () async {
      reachServer = false;
      await expectLater(repo.addExpense(draft), throwsA(isA<ApiException>()));
      reachServer = true;

      await repo.addExpense(draft);
      expect(database, hasLength(1));
    });

    test('khoan giong het co tu truoc khong bi nham la khoan vua gui',
        () async {
      database.add({
        ...draft.toJson(),
        'id': 1,
        'photos': <Object>[],
        'createdAt': DateTime.now()
            .subtract(const Duration(hours: 1))
            .toUtc()
            .toIso8601String(),
      });
      reachServer = false;
      await expectLater(repo.addExpense(draft), throwsA(isA<ApiException>()));
      reachServer = true;

      await repo.addExpense(draft);
      expect(database, hasLength(2));
    });
  });
}

class _Auth extends MockAuthRepository {
  _Auth(this.name);

  final String name;

  @override
  AccountProfile? get currentUser =>
      AccountProfile(email: 'a@b.vn', displayName: name);

  @override
  Future<void> login(String email, String password) async {}
}
