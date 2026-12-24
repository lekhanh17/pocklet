import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocklet/core/errors.dart';
import 'package:pocklet/core/format.dart';
import 'package:pocklet/l10n/app_strings.dart';
import 'package:pocklet/models/category.dart';
import 'package:pocklet/models/income.dart';
import 'package:pocklet/providers/language_provider.dart';
import 'package:pocklet/widgets/language_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Man con la const: chi doi chu neu RebuildOnLanguageChange chay dung.
class _Child extends StatelessWidget {
  const _Child();

  @override
  Widget build(BuildContext context) => Text(tr.logout);
}

class _App extends ConsumerWidget {
  const _App();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(languageProvider);
    return MaterialApp(
      builder: (_, child) =>
          RebuildOnLanguageChange(language: language, child: child!),
      home: const Scaffold(
        body: Column(children: [LanguagePicker(), _Child()]),
      ),
    );
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    setAppLanguage(AppLanguage.vi);
  });
  // Tra ve tieng Viet de khong anh huong test khac
  tearDown(() => setAppLanguage(AppLanguage.vi));

  test('Tien va ngay theo ngon ngu', () {
    final day = DateTime(2026, 11, 17);
    expect(formatVnd(45000), '45.000 ₫');
    expect(formatShort(1200000), '1,2tr');
    expect(formatFullDay(day), 'Thứ Ba, 17/11');
    expect(formatMonth(day), 'Tháng 11, 2026');

    setAppLanguage(AppLanguage.en);
    expect(formatVnd(45000), '₫45,000');
    expect(formatShort(1200000), '1.2M');
    expect(formatShort(2000000), '2M');
    expect(formatFullDay(day), 'Tuesday, 17/11');
    expect(formatMonth(day), 'November 2026');
  });

  test('So it, so nhieu trong tieng Anh', () {
    setAppLanguage(AppLanguage.en);
    expect(tr.photoCount(1), '1 photo');
    expect(tr.photoCount(3), '3 photos');
  });

  test('Danh muc mac dinh duoc dich, danh muc tu dat giu nguyen', () {
    const food = ExpenseCategory(
        id: 1, name: 'Ăn uống', iconName: 'restaurant', colorHex: '#E07A5F');
    const mine = ExpenseCategory(
        id: 9,
        name: 'Mua sắm',
        iconName: 'more_horiz',
        colorHex: '#78716C',
        isDefault: false);
    expect(food.name, 'Ăn uống');

    setAppLanguage(AppLanguage.en);
    expect(food.name, 'Food & drinks');
    expect(mine.name, 'Mua sắm');
    expect(incomeSourceLabel('Lương'), 'Salary');
  });

  test('Loi cua server duoc dich, cau la thi giu nguyen', () {
    const known = ApiException('Email hoặc mật khẩu không đúng');
    const unknown = ApiException('Câu chưa có trong bảng');
    expect(friendlyError(known), 'Email hoặc mật khẩu không đúng');

    setAppLanguage(AppLanguage.en);
    expect(friendlyError(known), 'Incorrect email or password');
    expect(friendlyError(unknown), 'Câu chưa có trong bảng');
  });

  test('Mo lai app van dung ngon ngu da chon', () async {
    SharedPreferences.setMockInitialValues({'app_language': 'en'});
    await loadSavedLanguage();
    expect(appLanguage, AppLanguage.en);
  });

  testWidgets('Chon English thi ca widget const cung doi chu va duoc luu lai',
      (tester) async {
    await tester.pumpWidget(const ProviderScope(child: _App()));
    expect(find.text('Đăng xuất'), findsOneWidget);

    await tester.tap(find.byType(LanguagePicker));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();

    expect(find.text('Log out'), findsOneWidget);
    expect(find.text('Đăng xuất'), findsNothing);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('app_language'), 'en');
  });
}
