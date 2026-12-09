import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/errors.dart';
import '../../data/auth_repository.dart';

class ChangePasswordScreen extends ConsumerStatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  ConsumerState<ChangePasswordScreen> createState() =>
      _ChangePasswordScreenState();
}

class _ChangePasswordScreenState
    extends ConsumerState<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _showPasswords = false;
  bool _saving = false;

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();
    setState(() => _saving = true);

    try {
      await ref.read(authRepositoryProvider).changePassword(
            _currentController.text,
            _newController.text,
          );
    } catch (e) {
      if (!mounted) return;

      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(friendlyError(e))),
      );
      return;
    }

    if (!mounted) return;

    // Trả kết quả thành công về màn tài khoản.
    Navigator.of(context).pop(true);
  }

  Widget _passwordField({
    required String label,
    required TextEditingController controller,
    required String? Function(String?) validator,
  }) {
    return TextFormField(
      controller: controller,
      enabled: !_saving,
      obscureText: !_showPasswords,
      autocorrect: false,
      enableSuggestions: false,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: const Icon(Icons.lock_outline),
        border: const OutlineInputBorder(),
      ),
      validator: validator,
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_saving,
      child: Scaffold(
        appBar: AppBar(title: const Text('Đổi mật khẩu')),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _passwordField(
                    label: 'Mật khẩu hiện tại',
                    controller: _currentController,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Nhập mật khẩu hiện tại';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  _passwordField(
                    label: 'Mật khẩu mới',
                    controller: _newController,
                    validator: (value) {
                      if (value == null || value.length < 8) {
                        return 'Mật khẩu mới phải có ít nhất 8 ký tự';
                      }
                      if (value == _currentController.text) {
                        return 'Mật khẩu mới phải khác mật khẩu hiện tại';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  _passwordField(
                    label: 'Nhập lại mật khẩu mới',
                    controller: _confirmController,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Nhập lại mật khẩu mới';
                      }
                      if (value != _newController.text) {
                        return 'Mật khẩu nhập lại không khớp';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 8),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Hiện mật khẩu'),
                    value: _showPasswords,
                    onChanged: _saving
                        ? null
                        : (value) => setState(
                              () => _showPasswords = value ?? false,
                            ),
                    controlAffinity: ListTileControlAffinity.leading,
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: _saving ? null : _save,
                    child: Text(
                      _saving ? 'Đang lưu…' : 'Đổi mật khẩu',
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}