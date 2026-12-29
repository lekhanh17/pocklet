import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../l10n/app_strings.dart';
import '../../providers/app_providers.dart';
import 'register_screen.dart';

import '../../core/errors.dart';
import '../../data/auth_repository.dart';
import '../../widgets/language_picker.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _showPassword = false;
  bool _loading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (_loading || !_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();
    setState(() => _loading = true);

    try {
      await ref.read(authRepositoryProvider).login(
            _emailController.text,
            _passwordController.text,
          );
    } catch (e) {
      if (!mounted) return;

      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(friendlyError(e))),
      );
      return;
    }

    if (!mounted) return;

    final user = ref.read(authRepositoryProvider).currentUser;

    if (user == null) {
      setState(() => _loading = false);
      return;
    }

    ref.read(currentUserNameProvider.notifier).load(user.displayName);

    ref.read(currentUserEmailProvider.notifier).state = user.email;

    // Tạm khởi tạo lại dữ liệu mẫu khi đăng nhập,
    // tránh hiển thị thay đổi của phiên tài khoản trước.
    ref.invalidate(expenseRepositoryProvider);
    ref.invalidate(categoriesProvider);
    refreshExpenseData(ref);
    ref.invalidate(tabIndexProvider);
    // Lịch về lại hôm nay (FR-14), không giữ tháng tài khoản trước đang xem.
    ref.invalidate(visibleMonthProvider);
    ref.invalidate(selectedDateProvider);

    ref.read(signedInProvider.notifier).state = true;
  }

  Future<void> _openRegister() async {
    final email = await Navigator.of(context).push<String>(
      // hiện email sẵn qua khi đăng kí
      MaterialPageRoute<String>(
        builder: (_) => const RegisterScreen(),
      ),
    );

    if (!mounted || email == null) return;

    _emailController.text = email; // hiện email sẵn qua khi đăng kí
    _passwordController.clear();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(tr.registerSuccess),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(tr.login),
        actions: const [LanguagePicker()],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Pocklet',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    tr.loginTagline,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 32),
                  TextFormField(
                    controller: _emailController,
                    enabled: !_loading,
                    keyboardType: TextInputType.emailAddress,
                    autocorrect: false,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      prefixIcon: Icon(Icons.email_outlined),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      final email = value?.trim() ?? '';

                      if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
                          .hasMatch(email)) {
                        return tr.enterValidEmail;
                      }

                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _passwordController,
                    enabled: !_loading,
                    obscureText: !_showPassword,
                    autocorrect: false,
                    enableSuggestions: false,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _login(),
                    decoration: InputDecoration(
                      labelText: tr.password,
                      prefixIcon: const Icon(Icons.lock_outline),
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        tooltip: tr.togglePassword,
                        onPressed: _loading
                            ? null
                            : () => setState(
                                  () => _showPassword = !_showPassword,
                                ),
                        icon: Icon(
                          _showPassword
                              ? Icons.visibility_off
                              : Icons.visibility,
                        ),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return tr.enterPassword;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: _loading ? null : _login,
                    child: Text(
                      _loading ? tr.loggingIn : tr.login,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: _loading ? null : _openRegister,
                    child: Text(tr.noAccountRegister),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
