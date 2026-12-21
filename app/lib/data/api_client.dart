import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../core/errors.dart';

/// Dia chi API. Mac dinh la may ao Android goi API tren laptop.
/// Dien thoai that (cung Wi-Fi voi laptop):
///   flutter run --dart-define=API_URL=http://192.168.1.10:5080
const apiBaseUrl =
    String.fromEnvironment('API_URL', defaultValue: 'http://10.0.2.2:5080');

/// Chay bang du lieu mau, khong can API:
///   flutter run --dart-define=USE_MOCK=true
const useMockData = bool.fromEnvironment('USE_MOCK');

/// Phien dang nhap: token JWT va thong tin nguoi dung (AuthResponse cua API).
class ApiSession {
  const ApiSession({
    required this.token,
    required this.expiresAt,
    required this.userId,
    required this.email,
    required this.displayName,
  });

  final String token;
  final DateTime expiresAt;
  final int userId;
  final String email;
  final String displayName;

  bool get isExpired => !DateTime.now().isBefore(expiresAt);

  /// Doc `{token, expiresAt, user: {id, email, displayName}}`.
  factory ApiSession.fromJson(Map<String, dynamic> json) {
    final user = json['user'] as Map<String, dynamic>;
    return ApiSession(
      token: json['token'] as String,
      expiresAt: DateTime.parse(json['expiresAt'] as String),
      userId: user['id'] as int,
      email: user['email'] as String,
      displayName: user['displayName'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
        'token': token,
        'expiresAt': expiresAt.toIso8601String(),
        'user': {'id': userId, 'email': email, 'displayName': displayName},
      };

  ApiSession copyWith({String? displayName}) => ApiSession(
        token: token,
        expiresAt: expiresAt,
        userId: userId,
        email: email,
        displayName: displayName ?? this.displayName,
      );
}

/// Goi API qua HTTP: gan token, doc JSON, doi loi ProblemDetails thanh ApiException.
/// Token luu trong shared_preferences de mo lai app khong phai dang nhap lai (token han 7 ngay).
class ApiClient {
  ApiClient({
    required this.baseUrl,
    required SharedPreferences prefs,
    http.Client? httpClient,
  })  : _prefs = prefs,
        _http = httpClient ?? http.Client() {
    _session = _restoreSession();
  }

  static const _sessionKey = 'api_session';
  static const _timeout = Duration(seconds: 20);

  final String baseUrl;
  final SharedPreferences _prefs;
  final http.Client _http;

  ApiSession? _session;

  /// Goi khi server tra 401 voi mot request da co token (token het han).
  /// Dat trong main.dart de dua app ve man Dang nhap.
  void Function()? onUnauthorized;

  ApiSession? get session => _session;

  String? get token => _session?.token;

  Map<String, String> get authHeaders =>
      {if (token != null) 'Authorization': 'Bearer $token'};

  ApiSession? _restoreSession() {
    final raw = _prefs.getString(_sessionKey);
    if (raw == null) return null;
    try {
      final s = ApiSession.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      if (s.isExpired) {
        _prefs.remove(_sessionKey);
        return null;
      }
      return s;
    } catch (_) {
      // Du lieu cu hong: bo di, bat dang nhap lai.
      _prefs.remove(_sessionKey);
      return null;
    }
  }

  Future<void> saveSession(ApiSession session) async {
    _session = session;
    await _prefs.setString(_sessionKey, jsonEncode(session.toJson()));
  }

  Future<void> clearSession() async {
    _session = null;
    await _prefs.remove(_sessionKey);
  }

  Uri uri(String path, [Map<String, Object?>? query]) {
    final params = <String, String>{
      if (query != null)
        for (final e in query.entries)
          if (e.value != null) e.key: '${e.value}',
    };
    return Uri.parse('$baseUrl$path')
        .replace(queryParameters: params.isEmpty ? null : params);
  }

  Future<dynamic> get(String path, {Map<String, Object?>? query}) =>
      _send('GET', path, query: query);

  Future<dynamic> post(String path, [Object? body]) =>
      _send('POST', path, body: body);

  Future<dynamic> put(String path, [Object? body]) =>
      _send('PUT', path, body: body);

  Future<dynamic> patch(String path, [Object? body]) =>
      _send('PATCH', path, body: body);

  Future<dynamic> delete(String path) => _send('DELETE', path);

  /// Tai file len (multipart/form-data). [fileField] la ten truong file.
  Future<dynamic> upload(
    String path, {
    required String filePath,
    String fileField = 'file',
    Map<String, String> fields = const {},
  }) {
    return _guard(() async {
      final request = http.MultipartRequest('POST', uri(path))
        ..headers.addAll(authHeaders)
        ..headers['Accept'] = 'application/json'
        ..fields.addAll(fields)
        ..files.add(await http.MultipartFile.fromPath(fileField, filePath));
      final streamed = await _http.send(request).timeout(_timeout);
      return http.Response.fromStream(streamed);
    });
  }

  Future<dynamic> _send(
    String method,
    String path, {
    Map<String, Object?>? query,
    Object? body,
  }) {
    return _guard(() async {
      final request = http.Request(method, uri(path, query))
        ..headers.addAll(authHeaders)
        ..headers['Accept'] = 'application/json';
      if (body != null) {
        request.headers['Content-Type'] = 'application/json; charset=utf-8';
        request.body = jsonEncode(body);
      }
      final streamed = await _http.send(request).timeout(_timeout);
      return http.Response.fromStream(streamed);
    });
  }

  /// Chay request, doi loi mang va ma loi HTTP thanh ApiException.
  Future<dynamic> _guard(Future<http.Response> Function() run) async {
    final hadToken = token != null;
    http.Response res;
    try {
      res = await run();
    } on TimeoutException {
      throw const ApiException(
          'Máy chủ không phản hồi. Kiểm tra API đang chạy rồi thử lại.');
    } on SocketException {
      throw ApiException(
          'Không kết nối được máy chủ ($baseUrl). Kiểm tra API đang chạy và cùng mạng.');
    } on http.ClientException {
      throw ApiException(
          'Không kết nối được máy chủ ($baseUrl). Kiểm tra API đang chạy và cùng mạng.');
    }

    final text = utf8.decode(res.bodyBytes);
    if (res.statusCode >= 200 && res.statusCode < 300) {
      return text.isEmpty ? null : jsonDecode(text);
    }

    if (res.statusCode == 401 && hadToken) {
      await clearSession();
      onUnauthorized?.call();
      throw const ApiException(
          'Phiên đăng nhập đã hết hạn. Hãy đăng nhập lại.',
          statusCode: 401);
    }
    throw ApiException(_problemMessage(text, res.statusCode),
        statusCode: res.statusCode);
  }

  /// Lay cau thong bao tu ProblemDetails `{title, detail, errors: {truong: [..]}}`.
  static String _problemMessage(String text, int status) {
    try {
      final json = jsonDecode(text);
      if (json is Map<String, dynamic>) {
        final errors = json['errors'];
        if (errors is Map && errors.isNotEmpty) {
          final first = errors.values.first;
          if (first is List && first.isNotEmpty) return '${first.first}';
        }
        final detail = json['detail'];
        if (detail is String && detail.isNotEmpty) return detail;
        final title = json['title'];
        if (title is String && title.isNotEmpty) return title;
      }
    } catch (_) {
      // Body khong phai JSON: dung cau chung ben duoi.
    }
    return switch (status) {
      403 => 'Bạn không có quyền thực hiện thao tác này.',
      404 => 'Không tìm thấy dữ liệu.',
      >= 500 => 'Máy chủ gặp lỗi ($status). Thử lại sau.',
      _ => 'Yêu cầu không hợp lệ ($status).',
    };
  }
}

/// ApiClient dung chung. Tao trong main.dart roi override vao ProviderScope.
final apiClientProvider = Provider<ApiClient>(
  (ref) => throw UnimplementedError('apiClientProvider phai duoc override trong main.dart'),
);