import 'api_client.dart';
import 'auth_repository.dart';

/// Tai khoan that qua API (FR-01 den FR-04).
/// Token va thong tin nguoi dung luu trong ApiClient (shared_preferences).
class ApiAuthRepository implements AuthRepository {
  ApiAuthRepository(this._api);

  final ApiClient _api;

  @override
  AccountProfile? get currentUser {
    final s = _api.session;
    if (s == null) return null;
    return AccountProfile(email: s.email, displayName: s.displayName);
  }

  /// POST /api/auth/register. Dang ky xong quay ve man Dang nhap
  /// (giong ban mau) nen khong giu token server tra ve.
  @override
  Future<void> register(String name, String email, String password) async {
    await _api.post('/api/auth/register', {
      'email': email.trim().toLowerCase(),
      'password': password,
      'displayName': name.trim(),
    });
  }

  /// POST /api/auth/login, luu token de goi cac API khac.
  @override
  Future<void> login(String email, String password) async {
    final json = await _api.post('/api/auth/login', {
      'email': email.trim().toLowerCase(),
      'password': password,
    }) as Map<String, dynamic>;
    await _api.saveSession(ApiSession.fromJson(json));
  }

  @override
  void logout() {
    _api.clearSession();
  }

  /// PUT /api/me
  @override
  Future<void> updateDisplayName(String name) async {
    final cleaned = name.trim();
    if (cleaned.isEmpty || cleaned.length > 50) {
      throw ArgumentError('Tên phải có từ 1 đến 50 ký tự');
    }
    final user =
        await _api.put('/api/me', {'displayName': cleaned}) as Map<String, dynamic>;
    final s = _api.session;
    if (s != null) {
      await _api.saveSession(
          s.copyWith(displayName: user['displayName'] as String? ?? cleaned));
    }
  }

  /// PUT /api/me/password (server tra 204).
  @override
  Future<void> changePassword(String currentPassword, String newPassword) async {
    if (newPassword.length < 8) {
      throw ArgumentError('Mật khẩu mới phải có ít nhất 8 ký tự');
    }
    if (newPassword == currentPassword) {
      throw ArgumentError('Mật khẩu mới phải khác mật khẩu hiện tại');
    }
    await _api.put('/api/me/password', {
      'currentPassword': currentPassword,
      'newPassword': newPassword,
    });
  }
}