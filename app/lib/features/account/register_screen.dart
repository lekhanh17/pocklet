import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/errors.dart';
import '../../data/auth_repository.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _showPasswords = false;
  bool _loading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (_loading || !_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();
    setState(() => _loading = true);

    final email = _emailController.text.trim().toLowerCase();

    try {
      await ref.read(authRepositoryProvider).register(
            _nameController.text,
            email,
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

    // Trả email về màn đăng nhập.
    Navigator.of(context).pop(email);
  }

  Widget _field({
    required String label,
    required TextEditingController controller,
    required String? Function(String?) validator,
    bool password = false,
    bool email = false,
  }) {
    return TextFormField(
      controller: controller,
      enabled: !_loading,
      obscureText: password && !_showPasswords,
      autocorrect: false,
      enableSuggestions: !password,
      keyboardType: email ? TextInputType.emailAddress : TextInputType.text,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      validator: validator,
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_loading,
      child: Scaffold(
        appBar: AppBar(title: const Text('Đăng ký')),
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
                    _field(
                      label: 'Tên hiển thị',
                      controller: _nameController,
                      validator: (value) {
                        final name = value?.trim() ?? '';

                        if (name.isEmpty || name.length > 50) {
                          return 'Tên phải có từ 1 đến 50 ký tự';
                        }

                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    _field(
                      label: 'Email',
                      controller: _emailController,
                      email: true,
                      validator: (value) {
                        final email = value?.trim() ?? '';

                        if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
                            .hasMatch(email)) {
                          return 'Nhập email hợp lệ';
                        }

                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    _field(
                      label: 'Mật khẩu',
                      controller: _passwordController,
                      password: true,
                      validator: (value) {
                        if (value == null || value.length < 8) {
                          return 'Mật khẩu phải có ít nhất 8 ký tự';
                        }

                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    _field(
                      label: 'Nhập lại mật khẩu',
                      controller: _confirmController,
                      password: true,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Nhập lại mật khẩu';
                        }
                        if (value != _passwordController.text) {
                          return 'Mật khẩu nhập lại không khớp';
                        }

                        return null;
                      },
                    ),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Hiện mật khẩu'),
                      value: _showPasswords,
                      onChanged: _loading
                          ? null
                          : (value) => setState(
                                () => _showPasswords = value ?? false,
                              ),
                      controlAffinity: ListTileControlAffinity.leading,
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: _loading ? null : _register,
                      child: Text(
                        _loading ? 'Đang đăng ký…' : 'Đăng ký',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
