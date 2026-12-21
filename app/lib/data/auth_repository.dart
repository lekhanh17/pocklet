import 'package:flutter_riverpod/flutter_riverpod.dart';

// Thông tin được phép đưa lên giao diện, không chứa mật khẩu.
class AccountProfile {
  const AccountProfile({
    required this.email,
    required this.displayName,
  });

  final String email;
  final String displayName;
}

// Dữ liệu nội bộ, chỉ dùng cho bản demo.
class _DemoAccount {
  _DemoAccount({
    required this.email,
    required this.displayName,
    required this.password,
  });

  final String email;
  String displayName;
  String password;
}

abstract class AuthRepository {
  AccountProfile? get currentUser;

  Future<void> register(
    String name,
    String email,
    String password,
  );

  Future<void> login(String email, String password);

  void logout();

  Future<void> updateDisplayName(String name);

  Future<void> changePassword(
    String currentPassword,
    String newPassword,
  );
}

class MockAuthRepository implements AuthRepository {
  final Map<String, _DemoAccount> _accounts = {
    'demo@pocklet.vn': _DemoAccount(
      email: 'demo@pocklet.vn',
      displayName: 'Khánh Lê',
      password: 'Demo@1234',
    ),
  };

  String? _currentEmail;

  @override
  AccountProfile? get currentUser {
    final account = _accounts[_currentEmail];
    if (account == null) return null;

    return AccountProfile(
      email: account.email,
      displayName: account.displayName,
    );
  }

  @override
  Future<void> register(
    String name,
    String email,
    String password,
  ) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));

    final cleanedName = name.trim();
    final cleanedEmail = email.trim().toLowerCase();

    if (cleanedName.isEmpty || cleanedName.length > 50) {
      throw ArgumentError('Tên phải có từ 1 đến 50 ký tự');
    }

    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(cleanedEmail)) {
      throw ArgumentError('Email không hợp lệ');
    }

    if (password.length < 8) {
      throw ArgumentError('Mật khẩu phải có ít nhất 8 ký tự');
    }

    if (_accounts.containsKey(cleanedEmail)) {
      throw StateError('Email đã được đăng ký');
    }

    _accounts[cleanedEmail] = _DemoAccount(
      email: cleanedEmail,
      displayName: cleanedName,
      password: password,
    );

    // Đăng ký xong, người dùng quay lại màn đăng nhập.
  }

  @override
  Future<void> login(String email, String password) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));

    final cleanedEmail = email.trim().toLowerCase();
    final account = _accounts[cleanedEmail];

    if (account == null || account.password != password) {
      throw StateError('Email hoặc mật khẩu không đúng');
    }

    _currentEmail = account.email;
  }

  @override
  void logout() {
    _currentEmail = null;
  }

  @override
  Future<void> updateDisplayName(String name) async {
    final account = _accounts[_currentEmail];
    if (account == null) {
      throw StateError('Vui lòng đăng nhập');
    }

    final cleaned = name.trim();

    if (cleaned.isEmpty || cleaned.length > 50) {
      throw ArgumentError('Tên phải có từ 1 đến 50 ký tự');
    }

    account.displayName = cleaned;
  }

  @override
  Future<void> changePassword(
    String currentPassword,
    String newPassword,
  ) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));

    final account = _accounts[_currentEmail];
    if (account == null) {
      throw StateError('Vui lòng đăng nhập');
    }

    if (currentPassword != account.password) {
      throw StateError('Mật khẩu hiện tại không đúng');
    }

    if (newPassword.length < 8) {
      throw ArgumentError('Mật khẩu mới phải có ít nhất 8 ký tự');
    }

    if (newPassword == currentPassword) {
      throw ArgumentError('Mật khẩu mới phải khác mật khẩu hiện tại');
    }

    account.password = newPassword;
  }
}

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => MockAuthRepository(),
);

final signedInProvider = StateProvider<bool>((ref) => false);

final currentUserEmailProvider = StateProvider<String>(
  (ref) => '',
);