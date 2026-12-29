import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'data/api_auth_repository.dart';
import 'data/api_client.dart';
import 'data/api_expense_repository.dart';
import 'data/auth_repository.dart';
import 'providers/app_providers.dart';
import 'providers/language_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // NFR-06: chi man hinh doc
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await loadSavedLanguage();

  // flutter run --dart-define=USE_MOCK=true: chay du lieu mau, khong can API.
  if (useMockData) {
    runApp(const ProviderScope(child: PockletApp()));
    return;
  }

  final prefs = await SharedPreferences.getInstance();
  final api = ApiClient(baseUrl: apiBaseUrl, prefs: prefs);
  final auth = ApiAuthRepository(api);
  // Con token chua het han thi vao thang Trang chu, khong phai dang nhap lai.
  final user = auth.currentUser;

  final container = ProviderContainer(overrides: [
    apiClientProvider.overrideWithValue(api),
    authRepositoryProvider.overrideWithValue(auth),
    expenseRepositoryProvider
        .overrideWith((ref) => ApiExpenseRepository(ref.watch(apiClientProvider))),
    signedInProvider.overrideWith((ref) => user != null),
    currentUserEmailProvider.overrideWith((ref) => user?.email ?? ''),
  ]);

  // Token het han giua chung (server tra 401): quay ve man Dang nhap.
  api.onUnauthorized = () {
    container.read(sessionExpiredProvider.notifier).state = true;
    container.read(signedInProvider.notifier).state = false;
  };

  runApp(UncontrolledProviderScope(
    container: container,
    child: const PockletApp(),
  ));
}