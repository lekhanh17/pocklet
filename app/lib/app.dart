import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'data/auth_repository.dart';
import 'features/account/login_screen.dart';

import 'core/theme.dart';
import 'features/shell/home_shell.dart';

class PockletApp extends StatelessWidget {
  const PockletApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pocklet',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      // Giao dien tieng Viet, ke ca hop chon ngay gio cua Material
      locale: const Locale('vi'),
      supportedLocales: const [Locale('vi'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: const AuthGate(),
    );
  }
}
class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final signedIn = ref.watch(signedInProvider);

    return signedIn
        ? const HomeShell()
        : const LoginScreen();
  }
}
