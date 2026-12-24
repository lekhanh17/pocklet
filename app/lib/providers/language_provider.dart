import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/app_strings.dart';

const _languageKey = 'app_language';

/// Goi trong main() truoc runApp de man dau tien da dung ngon ngu da chon.
/// Lan dau mo app (chua chon) thi dung tieng Viet.
Future<void> loadSavedLanguage() async {
  final prefs = await SharedPreferences.getInstance();
  setAppLanguage(AppLanguage.fromCode(prefs.getString(_languageKey)));
}

/// Ngon ngu giao dien, luu tren may (khong can API).
class LanguageNotifier extends Notifier<AppLanguage> {
  @override
  AppLanguage build() => appLanguage;

  Future<void> choose(AppLanguage language) async {
    if (language == state) return;
    setAppLanguage(language);
    state = language;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_languageKey, language.code);
  }
}

final languageProvider =
    NotifierProvider<LanguageNotifier, AppLanguage>(LanguageNotifier.new);
