import 'app_strings.dart';

/// Tieng Anh.
class StringsEn extends AppStrings {
  const StringsEn();

  static const _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  /// 1 photo, 2 photos
  static String _n(int count, String one, String many) =>
      '$count ${count == 1 ? one : many}';

  @override
  String get groupSeparator => ',';
  @override
  String get decimalSeparator => '.';
  @override
  bool get currencySymbolFirst => true;
  @override
  String get millionSuffix => 'M';
  @override
  List<String> get weekdayNames => const [
        'Monday',
        'Tuesday',
        'Wednesday',
        'Thursday',
        'Friday',
        'Saturday',
        'Sunday',
      ];
  @override
  List<String> get weekdayShortNames =>
      const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  // Cau chua co trong bang thi giu nguyen cau cua server
  @override
  String serverMessage(String message) => _serverMessages[message] ?? message;
  @override
  String get cancel => 'Cancel';
  @override
  String get delete => 'Delete';
  @override
  String get save => 'Save';
  @override
  String get retry => 'Retry';
  @override
  String get skip => 'Skip';
  @override
  String get gotIt => 'Got it';
  @override
  String get add => 'Add';
  @override
  String get close => 'Close';
  @override
  String get next => 'Next';
  @override
  String get saving => 'Saving…';
  @override
  String get other => 'Other';
  @override
  String get previousMonth => 'Previous month';
  @override
  String get nextMonth => 'Next month';

  // Chung cho khoan chi
  @override
  String get category => 'Category';
  @override
  String get amount => 'Amount';
  @override
  String get photo => 'Photos';
  @override
  String get time => 'Time';
  @override
  String get receipt => 'Receipt';
  @override
  String get noteOptional => 'Note (optional)';
  @override
  String get expense => 'Expense';
  @override
  String get today => 'Today';
  @override
  String get yesterday => 'Yesterday';

  // Thanh dieu huong
  @override
  String get calendar => 'Calendar';
  @override
  String get capture => 'Capture';
  @override
  String get stats => 'Stats';
  @override
  String get budget => 'Budget';

  // Tai khoan
  @override
  String get account => 'Account';
  @override
  String get login => 'Log in';
  @override
  String get loggingIn => 'Logging in…';
  @override
  String get loginTagline => 'Track your spending every day';
  @override
  String get noAccountRegister => 'No account yet? Sign up';
  @override
  String get registerSuccess => 'Account created. Please log in.';
  @override
  String get register => 'Sign up';
  @override
  String get registering => 'Signing up…';
  @override
  String get password => 'Password';
  @override
  String get enterPassword => 'Enter your password';
  @override
  String get enterValidEmail => 'Enter a valid email';
  @override
  String get togglePassword => 'Show/hide password';
  @override
  String get showPassword => 'Show password';
  @override
  String get repeatPassword => 'Repeat password';
  @override
  String get passwordMismatch => 'Passwords do not match';
  @override
  String get passwordTooShort => 'Password must be at least 8 characters';
  @override
  String get changePassword => 'Change password';
  @override
  String get passwordChanged => 'Password changed';
  @override
  String get currentPassword => 'Current password';
  @override
  String get enterCurrentPassword => 'Enter your current password';
  @override
  String get newPassword => 'New password';
  @override
  String get repeatNewPassword => 'Repeat new password';
  @override
  String get newPasswordTooShort =>
      'New password must be at least 8 characters';
  @override
  String get newPasswordSame => 'New password must differ from the current one';
  @override
  String get currentPasswordWrong => 'Current password is incorrect';
  @override
  String get wrongLogin => 'Incorrect email or password';
  @override
  String get emailInvalid => 'Invalid email';
  @override
  String get emailTaken => 'This email is already registered';
  @override
  String get pleaseLogin => 'Please log in';
  @override
  String get logout => 'Log out';
  @override
  String get logoutTitle => 'Log out?';
  @override
  String get logoutMessage => 'Do you want to return to the login screen?';
  @override
  String get personalInfo => 'Personal information';
  @override
  String get displayName => 'Display name';
  @override
  String get editName => 'Edit name';
  @override
  String get enterName => 'Please enter a name';
  @override
  String get nameMax50 => 'Name can be at most 50 characters';
  @override
  String get nameLength => 'Name must be 1 to 50 characters';
  @override
  String get nameUpdated => 'Display name updated';
  @override
  String get language => 'Language';

  // Danh muc
  @override
  String get manageCategories => 'Manage categories';
  @override
  String get addCategory => 'Add category';
  @override
  String get editCategory => 'Edit category';
  @override
  String get deleteCategory => 'Delete category';
  @override
  String get categoryName => 'Category name';
  @override
  String get enterCategoryName => 'Enter a name of 1 to 50 characters';
  @override
  String get categoryAdded => 'Category added';
  @override
  String get categoryEdited => 'Category updated';
  @override
  String get categoryDeleted =>
      'Category deleted, its expenses were moved to Other';
  @override
  String get deleteCategoryMessage =>
      'Expenses in this category will be moved to Other. Amounts, notes and photos are kept.';
  @override
  String get noCategories => 'No categories yet';
  @override
  String get defaultCategoryLabel => 'Default category';
  @override
  String get personalCategoryLabel => 'Personal category';
  @override
  String get categoryNameLength => 'Category name must be 1 to 50 characters';
  @override
  String get categoryNameExists => 'This category name already exists';
  @override
  String get categoryNotFound => 'Category not found';
  @override
  String get categoryMissing => 'Category does not exist';
  @override
  String get cannotEditDefaultCategory => 'Default categories cannot be edited';
  @override
  String get cannotDeleteDefaultCategory =>
      'Default categories cannot be deleted';

  // Ngan sach
  @override
  String get newLimit => 'New limit';
  @override
  String get enterAmountRange => 'Enter 1 to ₫1,000,000,000';
  @override
  String get limitUpdated => 'Limit updated';
  @override
  String get totalBudget => 'Total budget';
  @override
  String get setLimit => 'Set limit';
  @override
  String get adjustLimit => 'Adjust limit';
  @override
  String get allSpending => 'All spending';
  @override
  String get noTotalBudget => 'No total budget set for this month.';
  @override
  String get budgetByCategory => 'Budget by category';
  @override
  String get addLimit => 'Add limit';
  @override
  String get categoriesWithoutLimit => 'Categories without a limit';
  @override
  String get noCategoryBudget => 'No category budgets set.';
  @override
  String get withinLimit => 'Within limit';
  @override
  String get nearLimit => 'Almost used up';
  @override
  String get overLimit => 'Over budget';
  @override
  String get monthlyBudget => 'Monthly budget';

  // Lich, tim kiem
  @override
  String get search => 'Search';
  @override
  String get futureDay => 'This day has not come yet';
  @override
  String get noExpenses => 'No expenses';
  @override
  String get noPhoto => 'No photo';
  @override
  String get viewPhoto => 'View photo';
  @override
  String get addPhoto => 'Add photo';
  @override
  String get searchHint => 'Note or category name';
  @override
  String get clearKeyword => 'Clear search';
  @override
  String get noMatches => 'No matching expenses';

  // Chup anh
  @override
  String get noCamera => 'No camera found on this device.';
  @override
  String get cameraDenied =>
      'Camera permission is off. Turn it on in Settings, or choose a photo from the gallery.';
  @override
  String get galleryFailed =>
      'Could not open the gallery. Check permissions in Settings.';
  @override
  String get cameraFailedPermission =>
      'Could not open the camera. Check permissions in Settings.';
  @override
  String get addNote => 'Add a note';
  @override
  String get addNoteHint => 'Add a note…';
  @override
  String get captureExpense => 'Capture expense';
  @override
  String get scanReceipt => 'Scan receipt';
  @override
  String get scanHint => 'Fit the whole receipt in the frame, in good light';
  @override
  String get scanning => 'Reading the receipt…';
  @override
  String get scanPhoneOnly =>
      'Receipt scanning only works on a phone or an Android emulator.';
  @override
  String get scanCheck => 'Yellow values are from the receipt. Please check.';
  @override
  String get scanNoTotal => 'Could not read the total. Please enter it.';
  @override
  String get fromGallery => 'Choose from gallery';
  @override
  String get switchCamera => 'Switch camera';
  @override
  String get enterWithoutPhoto => 'Enter without a photo';
  @override
  String get retake => 'Retake';
  @override
  String get takePhoto => 'Take a photo';

  // Form khoan chi
  @override
  String get newExpense => 'New expense';
  @override
  String get editExpense => 'Edit expense';
  @override
  String get deleteExpense => 'Delete expense';
  @override
  String get deleteExpenseTitle => 'Delete expense?';
  @override
  String get deleteExpenseMessage =>
      'The expense and its photos will be deleted.';
  @override
  String get unreadableTitle => 'Unreadable photos skipped';
  @override
  String get uploadFailedTitle => 'Photos not uploaded';
  @override
  String get removePhoto => 'Delete photo';
  @override
  String get markReceipt => 'Mark as receipt';
  @override
  String get futureTime => 'The time cannot be in the future';
  @override
  String get amountRange => 'Amount must be 1 to ₫1,000,000,000';
  @override
  String get limitRange => 'Limit must be 1 to ₫1,000,000,000';
  @override
  String get goalPositive => 'The goal must be greater than 0';
  @override
  String get expenseNotFound => 'Expense not found';
  @override
  String get photoNotFound => 'Photo not found';
  @override
  String get photoUnreadable =>
      'The photo is unreadable or its format is not supported';
  @override
  String get deletePhotoTitle => 'Delete photo?';
  @override
  String get deletePhotoMessage =>
      'The photo will be removed. The expense itself is kept.';

  // Thong ke, khoan thu
  @override
  String get income => 'Income';
  @override
  String get spent => 'Spent';
  @override
  String get balance => 'Balance';
  @override
  String get totalSpentInMonth => 'Total spent this month';
  @override
  String get totalSpent => 'Total spent';
  @override
  String get noPreviousSpending =>
      'No spending last month, so there is nothing to compare.';
  @override
  String get sameAsPrevious => 'Same as last month.';
  @override
  String get comparisonNote =>
      'Compares the recorded totals of both months; the current month may not be over yet.';
  @override
  String get spendingByDay => 'Spending by day';
  @override
  String get spendingByCategory => 'Spending by category';
  @override
  String get noExpensesThisMonth => 'No expenses this month.';
  @override
  String get noExpensesInChart => 'No expenses in this month yet.';
  @override
  String get incomes => 'Income';
  @override
  String get noIncomesThisMonth => 'No income this month.';
  @override
  String get incomePrompt =>
      'Add income (salary, bonus...) to see how much is left this month.';
  @override
  String get addIncome => 'Add income';
  @override
  String get editIncome => 'Edit income';
  @override
  String get saveIncome => 'Save income';
  @override
  String get incomeEdited => 'Income updated';
  @override
  String get incomeDeleted => 'Income deleted';
  @override
  String get deleteIncomeTitle => 'Delete income?';
  @override
  String get incomeSource => 'Source';
  @override
  String get receivedDate => 'Date received';
  @override
  String get chooseSource => 'Choose a source';
  @override
  String get noteMax200 => 'Note can be at most 200 characters';
  @override
  String get incomeNotFound => 'Income not found';
  @override
  String get sourceSalary => 'Salary';
  @override
  String get sourceBonus => 'Bonus';
  @override
  String get sourcePartTime => 'Part-time job';
  @override
  String get sourceGift => 'Gift';

  // Phong pet, muc tieu thang
  @override
  String get spentToday => 'Spent today';
  @override
  String get viewCalendar => 'View calendar';
  @override
  String get history => 'History';
  @override
  String get changePet => 'Swap pet';
  @override
  String get tapToRetry => "Couldn't load. Tap to retry";
  @override
  String get tapToSetGoal => 'Tap to set a goal';
  @override
  String get monthlyGoal => 'Monthly spending goal';
  @override
  String get captureNew => 'Capture new';
  @override
  String get goalHint =>
      'Keep to your goal and your companion will stay healthy.';
  @override
  String get saveGoal => 'Save goal';
  @override
  String get choosePet => 'Choose a companion';
  @override
  String get choosePetHint =>
      'It stays chubby while you spend on pace, and gets thinner if you overspend.';
  @override
  String get petPig => 'Piggy';
  @override
  String get petCat => 'Kitty';
  @override
  String get petDog => 'Puppy';
  @override
  String get moodUnknown => 'Waiting for a goal';
  @override
  String get moodChubby => 'Chubby';
  @override
  String get moodHealthy => 'Healthy';
  @override
  String get moodThin => 'A bit thin';
  @override
  String get moodTired => 'Thin and tired';
  @override
  String get moodStarving => 'Starving';
  @override
  String get speechUnknown => 'Set a spending goal this month to feed me!';
  @override
  String get speechChubby => "I'm so full! You're spending wisely this month.";
  @override
  String get speechHealthy => 'Right on pace, keep it up!';
  @override
  String get speechThin => "I'm getting a little hungry…";
  @override
  String get speechTired => "I'm so tired… please spend a bit less.";
  @override
  String get speechStarving => "I'm starving, help me!";

  // Danh muc mac dinh
  @override
  String get catFood => 'Food & drinks';
  @override
  String get catTransport => 'Transport';
  @override
  String get catShopping => 'Shopping';
  @override
  String get catBills => 'Bills';
  @override
  String get catFun => 'Entertainment';
  @override
  String get catHealth => 'Health';
  @override
  String get catStudy => 'Education';

  // Loi chung
  @override
  String get loadFailed => 'Could not load data';
  @override
  String get checkNetwork => 'Check your connection and try again.';
  @override
  String get serverTimeout =>
      'The server did not respond. Check that the API is running and try again.';
  @override
  String get sessionExpired => 'Your session has expired. Please log in again.';
  @override
  String get forbidden => 'You are not allowed to do this.';
  @override
  String get notFound => 'Not found.';

  // Chuoi co tham so
  @override
  String screenComingSoon(String requirements) =>
      'This screen is coming later ($requirements).';
  @override
  String month(int month) => _months[month - 1];
  @override
  String monthYear(DateTime m) => '${_months[m.month - 1]} ${m.year}';
  @override
  String monthTitle(DateTime m) => '${_months[m.month - 1]} ${m.year}';
  @override
  String serverUnreachable(String url) =>
      'Could not reach the server ($url). Check that the API is running and on the same network.';
  @override
  String serverError(int status) => 'Server error ($status). Try again later.';
  @override
  String badRequest(int status) => 'Invalid request ($status).';
  @override
  String photosFull(int max) => 'This expense already has $max photos';
  @override
  String maxPhotos(int max) => 'At most $max photos per expense';
  @override
  String adjustLimitOf(String name) => 'Adjust limit: $name';
  @override
  String saveFailed(String error) => 'Could not save. $error';
  @override
  String loadFailedWith(String error) => 'Could not load data. $error';
  @override
  String limitLine(String amount) => 'Limit: $amount';
  @override
  String spentLine(String amount) => 'Spent: $amount';
  @override
  String usedPercent(int percent) => '$percent% used';
  @override
  String remainingLine(String amount) => 'Left: $amount';
  @override
  String overLine(String amount) => 'Over by: $amount';
  @override
  String calendarSummary(String total, int days) =>
      '$total · ${_n(days, 'day', 'days')} with photos';
  @override
  String expenseCount(int count) => _n(count, 'expense', 'expenses');
  @override
  String expenseSaved(String amount, String category) =>
      'Saved $amount · $category';
  @override
  String alertOver(String name, int percent) =>
      '$name: over budget ($percent%)';
  @override
  String alertNear(String name, int percent) =>
      '$name: almost used up ($percent%)';
  @override
  String cameraFailed(String code) => 'Could not open the camera ($code).';
  @override
  String captureFailed(String code) => 'Could not take the photo ($code)';
  @override
  String photoCount(int count) => _n(count, 'photo', 'photos');
  @override
  String deleteCategoryTitle(String name) => 'Delete category $name?';
  @override
  String deleteExpenseFailed(String error) =>
      'Could not delete the expense. $error';
  @override
  String saveExpenseFailed(String error) =>
      'Could not save the expense. $error';
  @override
  String unreadableMessage(int count) =>
      'The expense was saved, but ${_n(count, 'photo', 'photos')} could not be read '
      'and was not uploaded. You can add other photos later.';
  @override
  String uploadFailedMessage(int count) =>
      'The expense was saved, but ${_n(count, 'photo', 'photos')} could not be uploaded. '
      'Check your connection and try again.';
  @override
  String savedPhotosNote(int count) =>
      '${_n(count, 'photo', 'photos')} saved. New photos are added when you tap Save.';
  @override
  String photosOf(int count, int max) => 'Photos ($count/$max)';
  @override
  String raisePet(String name) => 'Adopt $name';
  @override
  String deletePhotoFailed(String error) =>
      'Could not delete the photo. $error';
  @override
  String searchMonth(DateTime m) => 'Search ${_months[m.month - 1]} ${m.year}';
  @override
  String searchSummary(int count, String total) =>
      '${_n(count, 'expense', 'expenses')} • Total $total';
  @override
  String incomeAdded(String amount) => 'Added income $amount';
  @override
  String saveIncomeFailed(String error) => 'Could not save the income. $error';
  @override
  String deleteIncomeFailed(String error) =>
      'Could not delete the income. $error';
  @override
  String statsLoadFailed(String error) => 'Could not load stats. $error';
  @override
  String comparison(bool increased, String amount, String percent) =>
      '${increased ? 'Up' : 'Down'} $amount ($percent%) from last month.';
  @override
  String previousMonthTotal(String amount) => 'Last month: $amount';
  @override
  String overspentIncome(String amount) =>
      'You spent $amount more than you earned this month.';
  @override
  String chartDay(int day, String amount) => 'Day $day\n$amount';
  @override
  String chartLegend(String amount) =>
      'Dashed line: daily spending for your goal ($amount). '
      'Red bars are days above it.';
  @override
  String saveGoalFailed(String error) => 'Could not save the goal. $error';
  @override
  String monthGoalTitle(int month) => '${_months[month - 1]} spending goal';
  @override
  String petLoadFailed(String error) => 'Could not load your companion. $error';
  @override
  String monthDaysLeft(int month, int days) =>
      '${_months[month - 1]} · ${_n(days, 'day', 'days')} left';
  @override
  String monthLastDay(int month) => 'Last day of ${_months[month - 1]}';
  @override
  String pace(int percent) => 'pace $percent%';
  @override
  String monthGoal(int month) => '${_months[month - 1]} goal';
  @override
  String overBy(String amount) => 'Over by $amount';
  @override
  String leftForToday(String amount) => '$amount left for today';
  @override
  String dailyFromTomorrow(String amount) => '$amount/day from tomorrow';
  @override
  String goalLine(String amount) => 'Goal $amount';
  @override
  String spentShort(String amount) => 'Spent $amount';
  @override
  String todaySummary(int count, int photos) =>
      '${_n(count, 'item', 'items')} · ${_n(photos, 'photo', 'photos')}';
}

/// Thong bao loi cua API (api/Pocklet.Api) -> tieng Anh.
const _serverMessages = {
  'Không tìm thấy': 'Not found',
  'Không tìm thấy khoản chi': 'Expense not found',
  'Không tìm thấy khoản thu': 'Income not found',
  'Không tìm thấy danh mục': 'Category not found',
  'Không tìm thấy ảnh': 'Photo not found',
  'Email không hợp lệ': 'Invalid email',
  'Email đã được dùng': 'This email is already registered',
  'Email hoặc mật khẩu không đúng': 'Incorrect email or password',
  'Nhập email': 'Enter your email',
  'Nhập mật khẩu': 'Enter your password',
  'Nhập mật khẩu hiện tại': 'Enter your current password',
  'Nhập mật khẩu mới': 'Enter a new password',
  'Mật khẩu hiện tại không đúng': 'Current password is incorrect',
  'Mật khẩu phải có ít nhất 8 ký tự': 'Password must be at least 8 characters',
  'Nhập tên hiển thị': 'Enter a display name',
  'Tên hiển thị tối đa 100 ký tự': 'Display name can be at most 100 characters',
  'Nhập tên danh mục': 'Enter a category name',
  'Tên danh mục đã có': 'This category name already exists',
  'Tên danh mục tối đa 50 ký tự': 'Category name can be at most 50 characters',
  'Không sửa được danh mục mặc định': 'Default categories cannot be edited',
  'Không xoá được danh mục mặc định': 'Default categories cannot be deleted',
  'Màu phải có dạng #RRGGBB': 'Color must look like #RRGGBB',
  'Chọn danh mục': 'Choose a category',
  'Danh mục không tồn tại': 'Category does not exist',
  'Có danh mục không tồn tại': 'A category does not exist',
  'Mỗi danh mục chỉ có một hạn mức mỗi tháng':
      'Each category can have only one limit per month',
  'Chọn thời điểm chi': 'Choose when you spent it',
  'Chọn thời điểm nhận': 'Choose when you received it',
  'Chọn nguồn thu': 'Choose a source',
  'Nguồn thu tối đa 50 ký tự': 'Source can be at most 50 characters',
  'Không chọn được thời điểm sau hiện tại': 'The time cannot be in the future',
  'Số tiền phải từ 1 đến 1.000.000.000 ₫': 'Amount must be 1 to ₫1,000,000,000',
  'Hạn mức phải từ 1 đến 1.000.000.000 ₫': 'Limit must be 1 to ₫1,000,000,000',
  'Ghi chú tối đa 200 ký tự': 'Note can be at most 200 characters',
  'Chọn ảnh': 'Choose a photo',
  'Mỗi khoản chi tối đa 5 ảnh': 'At most 5 photos per expense',
  'Ảnh lớn hơn 2 MB': 'The photo is larger than 2 MB',
  'Chỉ nhận ảnh JPEG hoặc PNG': 'Only JPEG or PNG photos are accepted',
  'Ngày kết thúc phải sau ngày bắt đầu':
      'The end date must be after the start date',
  'Chọn tháng': 'Choose a month',
  'Tháng phải có dạng yyyy-MM': 'Month must look like yyyy-MM',
};
