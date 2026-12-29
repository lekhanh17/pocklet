import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'data/auth_repository.dart';
import 'features/account/login_screen.dart';

import 'core/theme.dart';
import 'features/shell/home_shell.dart';
import 'l10n/app_strings.dart';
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

    ref.listen<bool>(signedInProvider, (_, signedIn) {
      if (signedIn) return;
      // Cac man mo chong len (form, Tai khoan...) che mat man Dang nhap: dong het
      Navigator.of(context).popUntil((route) => route.isFirst);

      final expired = ref.read(sessionExpiredProvider.notifier);
      if (!expired.state) return;
      expired.state = false;
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(SnackBar(content: Text(tr.sessionExpired)));
    });

    return signedIn ? const HomeShell() : const LoginScreen();
  }
}
