import 'package:flutter_riverpod/flutter_riverpod.dart';

abstract class AuthRepository {
  Future<void> changePassword(
    String currentPassword,
    String newPassword,
  );
}

// Chỉ dùng cho bản demo FE.
class MockAuthRepository implements AuthRepository {
  String _password = 'Demo@1234';

  @override
  Future<void> changePassword(
    String currentPassword,
    String newPassword,
  ) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));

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