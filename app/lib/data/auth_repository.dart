import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_strings.dart';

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
      throw ArgumentError(tr.nameLength);
    }

    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(cleanedEmail)) {
      throw ArgumentError(tr.emailInvalid);
    }

    if (password.length < 8) {
      throw ArgumentError(tr.passwordTooShort);
    }

    if (_accounts.containsKey(cleanedEmail)) {
      throw StateError(tr.emailTaken);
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
      throw StateError(tr.wrongLogin);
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
      throw StateError(tr.pleaseLogin);
    }

    final cleaned = name.trim();

    if (cleaned.isEmpty || cleaned.length > 50) {
      throw ArgumentError(tr.nameLength);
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
      throw StateError(tr.pleaseLogin);
    }

    if (currentPassword != account.password) {
      throw StateError(tr.currentPasswordWrong);
    }

    if (newPassword.length < 8) {
      throw ArgumentError(tr.newPasswordTooShort);
    }

    if (newPassword == currentPassword) {
      throw ArgumentError(tr.newPasswordSame);
    }

    account.password = newPassword;
  }
}

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => MockAuthRepository(),
);

final signedInProvider = StateProvider<bool>((ref) => false);

/// Server báo token hết hạn (401), khác với người dùng tự đăng xuất.
final sessionExpiredProvider = StateProvider<bool>((ref) => false);

final currentUserEmailProvider = StateProvider<String>(
  (ref) => '',
);