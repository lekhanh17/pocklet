import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../l10n/app_strings.dart';
import '../categories/categories_screen.dart';
import 'change_password_screen.dart';
import '../../core/errors.dart';
import '../../data/auth_repository.dart';

import '../../providers/app_providers.dart';
import '../../widgets/language_picker.dart';

class AccountScreen extends ConsumerStatefulWidget {
  const AccountScreen({super.key});

  @override
  ConsumerState<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends ConsumerState<AccountScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  bool _editing = false;
  bool _savingName = false;

  @override
  void initState() {
    super.initState();

    _nameController = TextEditingController(
      text: ref.read(currentUserNameProvider),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _startEditing() {
    _nameController.text = ref.read(currentUserNameProvider);
    setState(() => _editing = true);
  }

  void _cancelEditing() {
    _nameController.text = ref.read(currentUserNameProvider);
    setState(() => _editing = false);
  }

  Future<void> _saveName() async {
    if (_savingName || !_formKey.currentState!.validate()) return;
    setState(() => _savingName = true);

    try {
      // Ban API: PUT /api/me, loi (mat mang, ten sai) thi giu nguyen o nhap.
      await ref
          .read(authRepositoryProvider)
          .updateDisplayName(_nameController.text);
    } catch (e) {
      if (!mounted) return;
      setState(() => _savingName = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(friendlyError(e))),
      );
      return;
    }

    if (!mounted) return;
    ref.read(currentUserNameProvider.notifier).updateName(_nameController.text);

    setState(() {
      _editing = false;
      _savingName = false;
    });

    FocusScope.of(context).unfocus();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(tr.nameUpdated)),
    );
  }

  Future<void> _openChangePassword() async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => const ChangePasswordScreen(),
      ),
    );

    if (!mounted || changed != true) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(tr.passwordChanged)),
    );
  }

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(tr.logoutTitle),
        content: Text(tr.logoutMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(tr.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(tr.logout),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final session = ref.read(signedInProvider.notifier);

    ref.read(authRepositoryProvider).logout();

    // Đóng các màn đã mở trên Trang chủ.
    Navigator.of(context).popUntil((route) => route.isFirst);

    session.state = false;
  }

  @override
  Widget build(BuildContext context) {
    final name = ref.watch(currentUserNameProvider);
    final email = ref.watch(currentUserEmailProvider);
    final avatarLetter = name.isEmpty
        ? '?'
        : name.trim().split(RegExp(r'\s+')).last.substring(0, 1).toUpperCase();

    return Scaffold(
      appBar: AppBar(
        title: Text(tr.account),
        actions: [
          IconButton(
            tooltip: tr.manageCategories,
            icon: const Icon(Icons.category_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const CategoriesScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: CircleAvatar(
              radius: 36,
              child: Text(
                avatarLetter,
                style: const TextStyle(fontSize: 28),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            name,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 24),
          ListTile(
            leading: const Icon(Icons.lock_outline),
            title: Text(tr.changePassword),
            trailing: const Icon(Icons.chevron_right),
            onTap: _openChangePassword,
          ),
          ListTile(
            leading: const Icon(Icons.language),
            title: Text(tr.language),
            trailing: const LanguagePicker(),
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: Text(tr.logout),
            onTap: _logout,
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          tr.personalInfo,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      if (!_editing)
                        IconButton(
                          tooltip: tr.editName,
                          onPressed: _startEditing,
                          icon: const Icon(Icons.edit_outlined),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (_editing)
                    Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          TextFormField(
                            controller: _nameController,
                            autofocus: true,
                            maxLength: 50,
                            textCapitalization: TextCapitalization.words,
                            textInputAction: TextInputAction.done,
                            decoration: InputDecoration(
                              labelText: tr.displayName,
                              border: OutlineInputBorder(),
                            ),
                            validator: (value) {
                              final text = value?.trim() ?? '';

                              if (text.isEmpty) {
                                return tr.enterName;
                              }
                              if (text.length > 50) {
                                return tr.nameMax50;
                              }

                              return null;
                            },
                            onFieldSubmitted: (_) => _saveName(),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              TextButton(
                                onPressed: _cancelEditing,
                                child: Text(tr.cancel),
                              ),
                              const SizedBox(width: 8),
                              FilledButton(
                                onPressed: _savingName ? null : _saveName,
                                child: Text(tr.save),
                              ),
                            ],
                          ),
                        ],
                      ),
                    )
                  else
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.person_outline),
                      title: Text(tr.displayName),
                      subtitle: Text(name),
                    ),
                  const Divider(),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.email_outlined),
                    title: const Text('Email'),
                    subtitle: Text(email),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}