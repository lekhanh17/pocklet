import 'strings_en.dart';
import 'strings_vi.dart';

/// Ngon ngu giao dien. Them ngon ngu moi: them mot dong o day va mot file strings_xx.dart.
enum AppLanguage {
  vi('vi', 'Tiếng Việt'),
  en('en', 'English');

  const AppLanguage(this.code, this.label);

  /// Ma luu tren may va dung cho Locale.
  final String code;

  /// Ten hien trong hop chon, viet bang chinh ngon ngu do.
  final String label;

  static AppLanguage fromCode(String? code) =>
      values.firstWhere((l) => l.code == code, orElse: () => vi);
}

AppLanguage _language = AppLanguage.vi;

/// Ngon ngu dang dung. Man hinh muon theo doi thay doi thi watch languageProvider.
AppLanguage get appLanguage => _language;

/// Chi goi tu LanguageNotifier (hoac test).
void setAppLanguage(AppLanguage language) => _language = language;

/// Bang chu cua ngon ngu dang dung: `Text(tr.save)`, `Text(tr.photoCount(3))`.
AppStrings get tr => switch (_language) {
      AppLanguage.vi => const StringsVi(),
      AppLanguage.en => const StringsEn(),
    };

/// Danh sach moi cau chu tren giao dien. StringsVi va StringsEn phai co du,
/// thieu cau nao thi khong bien dich duoc.
abstract class AppStrings {
  const AppStrings();

  // So va ngay gio
  /// Dau ngan nghin: "45.000" / "45,000"
  String get groupSeparator;

  /// Dau thap phan: "1,2" / "1.2"
  String get decimalSeparator;

  /// Ky hieu tien dung truoc so: tieng Anh "₫45,000", tieng Viet "45.000 ₫".
  /// Tien van la VND o moi ngon ngu (database luu VND), chi doi cach viet.
  bool get currencySymbolFirst;

  /// Viet tat trieu: "1,2tr" / "1.2M"
  String get millionSuffix;

  /// Thu Hai dung dau.
  List<String> get weekdayNames;

  /// Nhan cot luoi lich, thu Hai dung dau (FR-13).
  List<String> get weekdayShortNames;

  /// Thong bao loi API tra ve bang tieng Viet, doi sang ngon ngu dang dung.
  String serverMessage(String message);
  String get cancel;
  String get delete;
  String get save;
  String get retry;
  String get skip;
  String get gotIt;
  String get add;
  String get close;
  String get next;
  String get saving;
  String get other;
  String get previousMonth;
  String get nextMonth;

  // Chung cho khoan chi
  String get category;
  String get amount;
  String get photo;
  String get time;
  String get receipt;
  String get noteOptional;
  String get expense;
  String get today;
  String get yesterday;

  // Thanh dieu huong
  String get calendar;
  String get capture;
  String get stats;
  String get budget;

  // Tai khoan
  String get account;
  String get login;
  String get loggingIn;
  String get loginTagline;
  String get noAccountRegister;
  String get registerSuccess;
  String get register;
  String get registering;
  String get password;
  String get enterPassword;
  String get enterValidEmail;
  String get togglePassword;
  String get showPassword;
  String get repeatPassword;
  String get passwordMismatch;
  String get passwordTooShort;
  String get changePassword;
  String get passwordChanged;
  String get currentPassword;
  String get enterCurrentPassword;
  String get newPassword;
  String get repeatNewPassword;
  String get newPasswordTooShort;
  String get newPasswordSame;
  String get currentPasswordWrong;
  String get wrongLogin;
  String get emailInvalid;
  String get emailTaken;
  String get pleaseLogin;
  String get logout;
  String get logoutTitle;
  String get logoutMessage;
  String get personalInfo;
  String get displayName;
  String get editName;
  String get enterName;
  String get nameMax50;
  String get nameLength;
  String get nameUpdated;
  String get language;

  // Danh muc
  String get manageCategories;
  String get addCategory;
  String get editCategory;
  String get deleteCategory;
  String get categoryName;
  String get enterCategoryName;
  String get categoryAdded;
  String get categoryEdited;
  String get categoryDeleted;
  String get deleteCategoryMessage;
  String get noCategories;
  String get defaultCategoryLabel;
  String get personalCategoryLabel;
  String get categoryNameLength;
  String get categoryNameExists;
  String get categoryNotFound;
  String get categoryMissing;
  String get cannotEditDefaultCategory;
  String get cannotDeleteDefaultCategory;

  // Ngan sach
  String get newLimit;
  String get enterAmountRange;
  String get limitUpdated;
  String get totalBudget;
  String get setLimit;
  String get adjustLimit;
  String get allSpending;
  String get noTotalBudget;
  String get budgetByCategory;
  String get addLimit;
  String get categoriesWithoutLimit;
  String get noCategoryBudget;
  String get withinLimit;
  String get nearLimit;
  String get overLimit;
  String get monthlyBudget;

  // Lich, tim kiem
  String get search;
  String get futureDay;
  String get noExpenses;
  String get noPhoto;
  String get viewPhoto;
  String get addPhoto;
  String get searchHint;
  String get clearKeyword;
  String get noMatches;

  // Chup anh
  String get noCamera;
  String get cameraDenied;
  String get galleryFailed;
  String get cameraFailedPermission;
  String get addNote;
  String get addNoteHint;
  String get captureExpense;
  String get scanReceipt;
  String get scanHint;
  String get scanning;
  String get scanPhoneOnly;
  String get scanCheck;
  String get scanNoTotal;
  String get fromGallery;
  String get switchCamera;
  String get enterWithoutPhoto;
  String get retake;
  String get takePhoto;

  // Form khoan chi
  String get newExpense;
  String get editExpense;
  String get deleteExpense;
  String get deleteExpenseTitle;
  String get deleteExpenseMessage;
  String get unreadableTitle;
  String get uploadFailedTitle;
  String get removePhoto;
  String get markReceipt;
  String get futureTime;
  String get amountRange;
  String get limitRange;
  String get goalPositive;
  String get expenseNotFound;
  String get photoNotFound;
  String get photoUnreadable;
  String get deletePhotoTitle;
  String get deletePhotoMessage;

  // Thong ke, khoan thu
  String get income;
  String get spent;
  String get balance;
  String get totalSpentInMonth;
  String get totalSpent;
  String get noPreviousSpending;
  String get sameAsPrevious;
  String get comparisonNote;
  String get spendingByDay;
  String get spendingByCategory;
  String get noExpensesThisMonth;
  String get noExpensesInChart;
  String get incomes;
  String get noIncomesThisMonth;
  String get incomePrompt;
  String get addIncome;
  String get editIncome;
  String get saveIncome;
  String get incomeEdited;
  String get incomeDeleted;
  String get deleteIncomeTitle;
  String get incomeSource;
  String get receivedDate;
  String get chooseSource;
  String get noteMax200;
  String get incomeNotFound;
  String get sourceSalary;
  String get sourceBonus;
  String get sourcePartTime;
  String get sourceGift;

  // Phong pet, muc tieu thang
  String get spentToday;
  String get viewCalendar;
  String get history;
  String get changePet;
  String get tapToRetry;
  String get tapToSetGoal;
  String get monthlyGoal;
  String get captureNew;
  String get goalHint;
  String get saveGoal;
  String get choosePet;
  String get choosePetHint;
  String get petPig;
  String get petCat;
  String get petDog;
  String get moodUnknown;
  String get moodChubby;
  String get moodHealthy;
  String get moodThin;
  String get moodTired;
  String get moodStarving;
  String get speechUnknown;
  String get speechChubby;
  String get speechHealthy;
  String get speechThin;
  String get speechTired;
  String get speechStarving;

  // Danh muc mac dinh
  String get catFood;
  String get catTransport;
  String get catShopping;
  String get catBills;
  String get catFun;
  String get catHealth;
  String get catStudy;

  // Loi chung
  String get loadFailed;
  String get checkNetwork;
  String get serverTimeout;
  String get sessionExpired;
  String get forbidden;
  String get notFound;

  // Chuoi co tham so
  String screenComingSoon(String requirements);
  String month(int month);
  String monthYear(DateTime m);
  String monthTitle(DateTime m);
  String serverUnreachable(String url);
  String serverError(int status);
  String badRequest(int status);
  String photosFull(int max);
  String maxPhotos(int max);
  String adjustLimitOf(String name);
  String saveFailed(String error);
  String loadFailedWith(String error);
  String limitLine(String amount);
  String spentLine(String amount);
  String usedPercent(int percent);
  String remainingLine(String amount);
  String overLine(String amount);
  String calendarSummary(String total, int days);
  String expenseCount(int count);
  String expenseSaved(String amount, String category);
  String alertOver(String name, int percent);
  String alertNear(String name, int percent);
  String cameraFailed(String code);
  String captureFailed(String code);
  String photoCount(int count);
  String deleteCategoryTitle(String name);
  String deleteExpenseFailed(String error);
  String saveExpenseFailed(String error);
  String unreadableMessage(int count);
  String uploadFailedMessage(int count);
  String savedPhotosNote(int count);
  String photosOf(int count, int max);
  String raisePet(String name);
  String deletePhotoFailed(String error);
  String searchMonth(DateTime m);
  String searchSummary(int count, String total);
  String incomeAdded(String amount);
  String saveIncomeFailed(String error);
  String deleteIncomeFailed(String error);
  String statsLoadFailed(String error);
  String comparison(bool increased, String amount, String percent);
  String previousMonthTotal(String amount);
  String overspentIncome(String amount);
  String chartDay(int day, String amount);
  String chartLegend(String amount);
  String saveGoalFailed(String error);
  String monthGoalTitle(int month);
  String petLoadFailed(String error);
  String monthDaysLeft(int month, int days);
  String monthLastDay(int month);
  String pace(int percent);
  String monthGoal(int month);
  String overBy(String amount);
  String leftForToday(String amount);
  String dailyFromTomorrow(String amount);
  String goalLine(String amount);
  String spentShort(String amount);
  String todaySummary(int count, int photos);
}
