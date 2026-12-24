import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'data/auth_repository.dart';
import 'features/account/login_screen.dart';

import 'core/theme.dart';
import 'features/shell/home_shell.dart';
import 'providers/language_provider.dart';
import 'widgets/language_picker.dart';

class PockletApp extends ConsumerWidget {
  const PockletApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(languageProvider);

    return MaterialApp(
      title: 'Pocklet',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      // Ngon ngu nguoi dung chon, ap dung ca hop chon ngay gio cua Material
      locale: Locale(language.code),
      supportedLocales: const [Locale('vi'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (context, child) => RebuildOnLanguageChange(
        language: language,
        child: child!,
      ),
      home: const AuthGate(),
    );
  }
}

class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final signedIn = ref.watch(signedInProvider);

    return signedIn ? const HomeShell() : const LoginScreen();
  }
}
