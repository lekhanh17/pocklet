import 'package:flutter_riverpod/flutter_riverpod.dart';

abstract class AuthRepository {
  Future<void> login(String email, String password);

  void logout();

  Future<void> changePassword(
    String currentPassword,
    String newPassword,
  );
}

// Chỉ mô phỏng cho FE, chưa gọi API hay cấp JWT.
class MockAuthRepository implements AuthRepository {
  String _password = 'Demo@1234';
  bool _signedIn = false;

  @override
  Future<void> login(String email, String password) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));

    if (email.trim().toLowerCase() != 'demo@pocklet.vn' ||
        password != _password) {
      throw StateError('Email hoặc mật khẩu không đúng');
    }

    _signedIn = true;
  }

  @override
  void logout() {
    _signedIn = false;
  }

  @override
  Future<void> changePassword(
    String currentPassword,
    String newPassword,
  ) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));

    if (!_signedIn) {
      throw StateError('Vui lòng đăng nhập');
    }

    if (currentPassword != _password) {
      throw StateError('Mật khẩu hiện tại không đúng');
    }

    if (newPassword.length < 8) {
      throw ArgumentError('Mật khẩu mới phải có ít nhất 8 ký tự');
    }

    if (newPassword == currentPassword) {
      throw ArgumentError('Mật khẩu mới phải khác mật khẩu hiện tại');
    }

    _password = newPassword;
  }
}

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => MockAuthRepository(),
);

// Trạng thái để giao diện biết nên hiện đăng nhập hay Trang chủ.
final signedInProvider = StateProvider<bool>((ref) => false);