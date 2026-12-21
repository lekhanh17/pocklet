import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pocklet/core/errors.dart';
import 'package:pocklet/data/api_auth_repository.dart';
import 'package:pocklet/data/api_client.dart';
import 'package:pocklet/data/api_expense_repository.dart';
import 'package:pocklet/models/income.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Phien dang nhap gia, con han 7 ngay.
Map<String, dynamic> _auth() => {
      'token': 'abc',
      'expiresAt':
          DateTime.now().add(const Duration(days: 7)).toUtc().toIso8601String(),
      'user': {'id': 1, 'email': 'demo@pocklet.vn', 'displayName': 'Demo'},
    };

http.Response _json(Object body, [int status = 200]) => http.Response.bytes(
      utf8.encode(jsonEncode(body)),
      status,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );

Future<ApiClient> _client(MockClient mock) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  return ApiClient(baseUrl: 'http://api', prefs: prefs, httpClient: mock);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Dang nhap luu token, mo lai app van con phien', () async {
    final api = await _client(MockClient((req) async {
      expect(req.url.path, '/api/auth/login');
      return _json(_auth());
    }));
    final auth = ApiAuthRepository(api);
    await auth.login(' Demo@Pocklet.vn ', 'Demo@1234');

    expect(auth.currentUser?.displayName, 'Demo');
    expect(api.authHeaders['Authorization'], 'Bearer abc');

    // Tao ApiClient moi tu cung SharedPreferences = mo lai app.
    final prefs = await SharedPreferences.getInstance();
    final reopened = ApiClient(baseUrl: 'http://api', prefs: prefs);
    expect(reopened.session?.email, 'demo@pocklet.vn');
  });

  test('Loi ProblemDetails hien cau tieng Viet cua server', () async {
    final api = await _client(MockClient((req) async => _json({
          'title': 'One or more validation errors occurred.',
          'status': 400,
          'errors': {
            'amount': ['Số tiền phải từ 1 đến 1.000.000.000 ₫'],
          },
        }, 400)));

    await expectLater(
      api.post('/api/expenses', {'amount': 0}),
      throwsA(isA<ApiException>().having(
          (e) => e.message, 'message', 'Số tiền phải từ 1 đến 1.000.000.000 ₫')),
    );
  });

  test('401 khi dang co token thi xoa phien va bao ve man Dang nhap', () async {
    var loggedOut = false;
    final api = await _client(MockClient((req) async {
      if (req.url.path == '/api/auth/login') return _json(_auth());
      return _json({'title': 'Unauthorized', 'status': 401}, 401);
    }));
    api.onUnauthorized = () => loggedOut = true;
    await ApiAuthRepository(api).login('demo@pocklet.vn', 'Demo@1234');

    await expectLater(api.get('/api/categories'), throwsA(isA<ApiException>()));
    expect(loggedOut, isTrue);
    expect(api.session, isNull);
  });

  test('getExpenses lay het cac trang', () async {
    Map<String, dynamic> item(int id) => {
          'id': id,
          'categoryId': 1,
          'amount': 10000,
          'spentAt': '2026-11-22T07:40:00+07:00',
          'note': null,
          'photos': <Object>[],
          'createdAt': '2026-11-22T07:41:00+07:00',
        };
    final pages = <String>[];
    final api = await _client(MockClient((req) async {
      final page = req.url.queryParameters['page']!;
      pages.add(page);
      final items = page == '1'
          ? List.generate(100, (i) => item(i + 1))
          : [item(101)];
      return _json({
        'items': items,
        'page': int.parse(page),
        'pageSize': 100,
        'totalCount': 101,
        'totalAmount': 1010000,
      });
    }));

    final list = await ApiExpenseRepository(api).getExpenses(
      from: DateTime(2026, 11, 1),
      to: DateTime(2026, 11, 30),
    );
    expect(list, hasLength(101));
    expect(pages, ['1', '2']);
  });

  test('Dat muc tieu thang giu nguyen ngan sach danh muc (PUT thay toan bo)',
      () async {
    Map<String, dynamic>? sent;
    final api = await _client(MockClient((req) async {
      if (req.method == 'GET') {
        return _json({
          'month': '2026-12',
          'total': {
            'categoryId': null,
            'name': 'Tổng',
            'limitAmount': 6000000,
            'spent': 0,
            'percent': 0,
            'level': 'ok',
          },
          'categories': [
            {
              'categoryId': 1,
              'name': 'Ăn uống',
              'limitAmount': 1500000,
              'spent': 0,
              'percent': 0,
              'level': 'ok',
            },
          ],
        });
      }
      sent = jsonDecode(req.body) as Map<String, dynamic>;
      return _json(<String, dynamic>{});
    }));

    await ApiExpenseRepository(api).setMonthlyBudget(DateTime(2026, 12), 3000000);

    expect(sent?['month'], '2026-12');
    expect(sent?['items'], [
      {'categoryId': null, 'limitAmount': 3000000},
      {'categoryId': 1, 'limitAmount': 1500000},
    ]);
  });

  test('Khoan thu: doc danh sach va gui dung JSON khi them', () async {
    Map<String, dynamic>? sent;
    final api = await _client(MockClient((req) async {
      expect(req.url.path, '/api/incomes');
      if (req.method == 'GET') {
        expect(req.url.queryParameters['from'], '2026-12-01');
        expect(req.url.queryParameters['to'], '2026-12-31');
        return _json({
          'items': [
            {
              'id': 3,
              'amount': 8000000,
              'receivedAt': '2026-12-05T09:00:00+07:00',
              'source': 'Lương',
              'note': null,
              'createdAt': '2026-12-05T09:01:00+07:00',
            },
          ],
          'totalAmount': 8000000,
        });
      }
      sent = jsonDecode(req.body) as Map<String, dynamic>;
      return _json({...sent!, 'id': 4, 'createdAt': '2026-12-10T08:00:00+07:00'}, 201);
    }));
    final repo = ApiExpenseRepository(api);

    final list = await repo.getIncomes(
        from: DateTime(2026, 12, 1), to: DateTime(2026, 12, 31));
    expect(list.single.source, 'Lương');
    expect(list.single.amount, 8000000);

    final added = await repo.addIncome(IncomeDraft(
      amount: 500000,
      receivedAt: DateTime(2026, 12, 10, 8),
      source: 'Thưởng',
    ));
    expect(sent?['amount'], 500000);
    expect(sent?['source'], 'Thưởng');
    expect(added.id, 4);
  });
}