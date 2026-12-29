import 'app_strings.dart';

/// Tieng Viet (mac dinh).
class StringsVi extends AppStrings {
  const StringsVi();

  @override
  String get groupSeparator => '.';
  @override
  String get decimalSeparator => ',';
  @override
  bool get currencySymbolFirst => false;
  @override
  String get millionSuffix => 'tr';
  @override
  List<String> get weekdayNames => const [
        'Thứ Hai',
        'Thứ Ba',
        'Thứ Tư',
        'Thứ Năm',
        'Thứ Sáu',
        'Thứ Bảy',
        'Chủ Nhật',
      ];
  @override
  List<String> get weekdayShortNames =>
      const ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];

  // API da tra san tieng Viet
  @override
  String serverMessage(String message) => message;
  @override
  String get cancel => 'Huỷ';
  @override
  String get delete => 'Xoá';
  @override
  String get save => 'Lưu';
  @override
  String get retry => 'Thử lại';
  @override
  String get skip => 'Bỏ qua';
  @override
  String get gotIt => 'Đã hiểu';
  @override
  String get add => 'Thêm';
  @override
  String get close => 'Đóng';
  @override
  String get next => 'Tiếp';
  @override
  String get saving => 'Đang lưu…';
  @override
  String get other => 'Khác';
  @override
  String get previousMonth => 'Tháng trước';
  @override
  String get nextMonth => 'Tháng sau';

  // Chung cho khoan chi
  @override
  String get category => 'Danh mục';
  @override
  String get amount => 'Số tiền';
  @override
  String get photo => 'Ảnh';
  @override
  String get time => 'Thời gian';
  @override
  String get receipt => 'Hoá đơn';
  @override
  String get noteOptional => 'Ghi chú (không bắt buộc)';
  @override
  String get expense => 'Khoản chi';
  @override
  String get today => 'Hôm nay';
  @override
  String get yesterday => 'Hôm qua';

  // Thanh dieu huong
  @override
  String get calendar => 'Lịch';
  @override
  String get capture => 'Chụp';
  @override
  String get stats => 'Thống kê';
  @override
  String get budget => 'Ngân sách';

  // Tai khoan
  @override
  String get account => 'Tài khoản';
  @override
  String get login => 'Đăng nhập';
  @override
  String get loggingIn => 'Đang đăng nhập…';
  @override
  String get loginTagline => 'Ghi lại chi tiêu mỗi ngày';
  @override
  String get noAccountRegister => 'Chưa có tài khoản? Đăng ký';
  @override
  String get registerSuccess =>
      'Đăng ký thành công. Hãy đăng nhập tài khoản mới.';
  @override
  String get register => 'Đăng ký';
  @override
  String get registering => 'Đang đăng ký…';
  @override
  String get password => 'Mật khẩu';
  @override
  String get enterPassword => 'Nhập mật khẩu';
  @override
  String get enterValidEmail => 'Nhập email hợp lệ';
  @override
  String get togglePassword => 'Ẩn/hiện mật khẩu';
  @override
  String get showPassword => 'Hiện mật khẩu';
  @override
  String get repeatPassword => 'Nhập lại mật khẩu';
  @override
  String get passwordMismatch => 'Mật khẩu nhập lại không khớp';
  @override
  String get passwordTooShort => 'Mật khẩu phải có ít nhất 8 ký tự';
  @override
  String get changePassword => 'Đổi mật khẩu';
  @override
  String get passwordChanged => 'Đã đổi mật khẩu';
  @override
  String get currentPassword => 'Mật khẩu hiện tại';
  @override
  String get enterCurrentPassword => 'Nhập mật khẩu hiện tại';
  @override
  String get newPassword => 'Mật khẩu mới';
  @override
  String get repeatNewPassword => 'Nhập lại mật khẩu mới';
  @override
  String get newPasswordTooShort => 'Mật khẩu mới phải có ít nhất 8 ký tự';
  @override
  String get newPasswordSame => 'Mật khẩu mới phải khác mật khẩu hiện tại';
  @override
  String get currentPasswordWrong => 'Mật khẩu hiện tại không đúng';
  @override
  String get wrongLogin => 'Email hoặc mật khẩu không đúng';
  @override
  String get emailInvalid => 'Email không hợp lệ';
  @override
  String get emailTaken => 'Email đã được đăng ký';
  @override
  String get pleaseLogin => 'Vui lòng đăng nhập';
  @override
  String get logout => 'Đăng xuất';
  @override
  String get logoutTitle => 'Đăng xuất?';
  @override
  String get logoutMessage => 'Bạn muốn quay về màn đăng nhập?';
  @override
  String get personalInfo => 'Thông tin cá nhân';
  @override
  String get displayName => 'Tên hiển thị';
  @override
  String get editName => 'Sửa tên';
  @override
  String get enterName => 'Vui lòng nhập tên';
  @override
  String get nameMax50 => 'Tên tối đa 50 ký tự';
  @override
  String get nameLength => 'Tên phải có từ 1 đến 50 ký tự';
  @override
  String get nameUpdated => 'Đã cập nhật tên hiển thị';
  @override
  String get language => 'Ngôn ngữ';

  // Danh muc
  @override
  String get manageCategories => 'Quản lý danh mục';
  @override
  String get addCategory => 'Thêm danh mục';
  @override
  String get editCategory => 'Sửa danh mục';
  @override
  String get deleteCategory => 'Xoá danh mục';
  @override
  String get categoryName => 'Tên danh mục';
  @override
  String get enterCategoryName => 'Nhập tên từ 1 đến 50 ký tự';
  @override
  String get categoryAdded => 'Đã thêm danh mục';
  @override
  String get categoryEdited => 'Đã sửa danh mục';
  @override
  String get categoryDeleted => 'Đã xoá danh mục và chuyển khoản chi sang Khác';
  @override
  String get deleteCategoryMessage =>
      'Các khoản chi thuộc danh mục này sẽ chuyển sang Khác. Số tiền, ghi chú và ảnh vẫn được giữ nguyên.';
  @override
  String get noCategories => 'Chưa có danh mục';
  @override
  String get defaultCategoryLabel => 'Danh mục mặc định';
  @override
  String get personalCategoryLabel => 'Danh mục cá nhân';
  @override
  String get categoryNameLength => 'Tên danh mục phải có từ 1 đến 50 ký tự';
  @override
  String get categoryNameExists => 'Tên danh mục đã tồn tại';
  @override
  String get categoryNotFound => 'Không tìm thấy danh mục';
  @override
  String get categoryMissing => 'Danh mục không tồn tại';
  @override
  String get cannotEditDefaultCategory => 'Không được sửa danh mục mặc định';
  @override
  String get cannotDeleteDefaultCategory => 'Không được xoá danh mục mặc định';

  // Ngan sach
  @override
  String get newLimit => 'Hạn mức mới';
  @override
  String get enterAmountRange => 'Nhập từ 1 đến 1.000.000.000 ₫';
  @override
  String get limitUpdated => 'Đã cập nhật hạn mức';
  @override
  String get totalBudget => 'Ngân sách tổng';
  @override
  String get setLimit => 'Đặt hạn mức';
  @override
  String get adjustLimit => 'Điều chỉnh hạn mức';
  @override
  String get allSpending => 'Toàn bộ chi tiêu';
  @override
  String get noTotalBudget => 'Tháng này chưa đặt ngân sách tổng.';
  @override
  String get budgetByCategory => 'Ngân sách theo danh mục';
  @override
  String get addLimit => 'Thêm hạn mức';
  @override
  String get categoriesWithoutLimit => 'Danh mục chưa có hạn mức';
  @override
  String get noCategoryBudget => 'Chưa đặt ngân sách danh mục.';
  @override
  String get withinLimit => 'Trong hạn mức';
  @override
  String get nearLimit => 'Sắp hết ngân sách';
  @override
  String get overLimit => 'Vượt ngân sách';
  @override
  String get monthlyBudget => 'Ngân sách tháng';

  // Lich, tim kiem
  @override
  String get search => 'Tìm kiếm';
  @override
  String get futureDay => 'Ngày này chưa tới';
  @override
  String get noExpenses => 'Không có khoản chi nào';
  @override
  String get noPhoto => 'Không có ảnh';
  @override
  String get viewPhoto => 'Xem ảnh';
  @override
  String get addPhoto => 'Thêm ảnh';
  @override
  String get searchHint => 'Ghi chú hoặc tên danh mục';
  @override
  String get clearKeyword => 'Xoá từ khoá';
  @override
  String get noMatches => 'Không có khoản chi phù hợp';

  // Chup anh
  @override
  String get noCamera => 'Không tìm thấy camera trên máy.';
  @override
  String get cameraDenied =>
      'Chưa cấp quyền camera. Bật trong Cài đặt của máy, hoặc chọn ảnh từ thư viện.';
  @override
  String get galleryFailed =>
      'Không mở được thư viện ảnh. Kiểm tra quyền trong Cài đặt.';
  @override
  String get cameraFailedPermission =>
      'Không mở được camera. Kiểm tra quyền trong Cài đặt.';
  @override
  String get addNote => 'Thêm ghi chú';
  @override
  String get addNoteHint => 'Thêm ghi chú…';
  @override
  String get captureExpense => 'Chụp khoản chi';
  @override
  String get scanReceipt => 'Quét hoá đơn';
  @override
  String get scanHint => 'Để cả hoá đơn nằm trong khung, đủ sáng';
  @override
  String get scanning => 'Đang đọc hoá đơn…';
  @override
  String get scanPhoneOnly =>
      'Quét hoá đơn chỉ chạy trên điện thoại hoặc máy ảo Android.';
  @override
  String get scanCheck => 'Phần tô vàng đọc từ hoá đơn, kiểm tra lại nhé.';
  @override
  String get scanNoTotal => 'Không đọc được tổng tiền, bạn nhập tay nhé.';
  @override
  String get fromGallery => 'Chọn từ thư viện';
  @override
  String get switchCamera => 'Đổi camera';
  @override
  String get enterWithoutPhoto => 'Nhập không có ảnh';
  @override
  String get retake => 'Chụp lại';
  @override
  String get takePhoto => 'Chụp ảnh';

  // Form khoan chi
  @override
  String get newExpense => 'Khoản chi mới';
  @override
  String get editExpense => 'Sửa khoản chi';
  @override
  String get deleteExpense => 'Xoá khoản chi';
  @override
  String get deleteExpenseTitle => 'Xoá khoản chi?';
  @override
  String get deleteExpenseMessage => 'Khoản chi và các ảnh đi kèm sẽ được xoá.';
  @override
  String get unreadableTitle => 'Bỏ qua ảnh không đọc được';
  @override
  String get uploadFailedTitle => 'Chưa tải được ảnh';
  @override
  String get removePhoto => 'Xoá ảnh';
  @override
  String get markReceipt => 'Đánh dấu là hoá đơn';
  @override
  String get futureTime => 'Không chọn được thời điểm sau hiện tại';
  @override
  String get amountRange => 'Số tiền phải từ 1 đến 1.000.000.000 ₫';
  @override
  String get limitRange => 'Hạn mức phải từ 1 đến 1.000.000.000 ₫';
  @override
  String get goalPositive => 'Mục tiêu phải lớn hơn 0';
  @override
  String get expenseNotFound => 'Không tìm thấy khoản chi';
  @override
  String get photoNotFound => 'Không tìm thấy ảnh';
  @override
  String get photoUnreadable =>
      'Ảnh không đọc được hoặc định dạng không hỗ trợ';
  @override
  String get deletePhotoTitle => 'Xoá ảnh?';
  @override
  String get deletePhotoMessage =>
      'Ảnh sẽ được bỏ khỏi khoản chi. Thông tin khoản chi vẫn được giữ nguyên.';

  // Thong ke, khoan thu
  @override
  String get income => 'Thu';
  @override
  String get spent => 'Chi';
  @override
  String get balance => 'Còn lại';
  @override
  String get totalSpentInMonth => 'Tổng chi trong tháng';
  @override
  String get totalSpent => 'Tổng chi';
  @override
  String get noPreviousSpending =>
      'Tháng trước không có chi tiêu, chưa tính tỷ lệ thay đổi.';
  @override
  String get sameAsPrevious => 'Bằng tháng trước.';
  @override
  String get comparisonNote =>
      'So sánh tổng đã ghi nhận của hai tháng; tháng hiện tại có thể chưa kết thúc.';
  @override
  String get spendingByDay => 'Chi theo ngày';
  @override
  String get spendingByCategory => 'Chi tiêu theo danh mục';
  @override
  String get noExpensesThisMonth => 'Tháng này chưa có khoản chi.';
  @override
  String get noExpensesInChart => 'Chưa có khoản chi nào trong tháng.';
  @override
  String get incomes => 'Khoản thu';
  @override
  String get noIncomesThisMonth => 'Tháng này chưa có khoản thu.';
  @override
  String get incomePrompt =>
      'Thêm khoản thu (lương, thưởng...) để biết tháng này còn dư bao nhiêu.';
  @override
  String get addIncome => 'Thêm khoản thu';
  @override
  String get editIncome => 'Sửa khoản thu';
  @override
  String get saveIncome => 'Lưu khoản thu';
  @override
  String get incomeEdited => 'Đã sửa khoản thu';
  @override
  String get incomeDeleted => 'Đã xoá khoản thu';
  @override
  String get deleteIncomeTitle => 'Xoá khoản thu?';
  @override
  String get incomeSource => 'Nguồn thu';
  @override
  String get receivedDate => 'Ngày nhận';
  @override
  String get chooseSource => 'Chọn nguồn thu';
  @override
  String get noteMax200 => 'Ghi chú tối đa 200 ký tự';
  @override
  String get incomeNotFound => 'Không tìm thấy khoản thu';
  @override
  String get sourceSalary => 'Lương';
  @override
  String get sourceBonus => 'Thưởng';
  @override
  String get sourcePartTime => 'Làm thêm';
  @override
  String get sourceGift => 'Được cho';

  // Phong pet, muc tieu thang
  @override
  String get spentToday => 'Hôm nay đã chi';
  @override
  String get viewCalendar => 'Xem lịch';
  @override
  String get history => 'Lịch sử';
  @override
  String get changePet => 'Đổi bạn';
  @override
  String get tapToRetry => 'Chưa tải được. Chạm để thử lại';
  @override
  String get tapToSetGoal => 'Chạm để đặt mục tiêu';
  @override
  String get monthlyGoal => 'Mục tiêu chi tháng';
  @override
  String get captureNew => 'Chụp khoản mới';
  @override
  String get goalHint =>
      'Chi đúng nhịp mục tiêu thì bạn đồng hành sẽ luôn khoẻ mạnh.';
  @override
  String get saveGoal => 'Lưu mục tiêu';
  @override
  String get choosePet => 'Chọn bạn đồng hành';
  @override
  String get choosePetHint =>
      'Bạn ấy béo tròn khi bạn chi đúng nhịp, và gầy dần nếu tiêu quá tay.';
  @override
  String get petPig => 'Heo đất';
  @override
  String get petCat => 'Mèo';
  @override
  String get petDog => 'Cún';
  @override
  String get moodUnknown => 'Chờ mục tiêu';
  @override
  String get moodChubby => 'Béo tròn';
  @override
  String get moodHealthy => 'Khoẻ mạnh';
  @override
  String get moodThin => 'Hơi gầy';
  @override
  String get moodTired => 'Gầy, mệt';
  @override
  String get moodStarving => 'Đói lả';
  @override
  String get speechUnknown => 'Đặt mục tiêu chi tháng này để nuôi mình nhé!';
  @override
  String get speechChubby => 'No căng luôn! Tháng này bạn tiêu khéo quá.';
  @override
  String get speechHealthy => 'Đang đúng nhịp, giữ vậy nhé!';
  @override
  String get speechThin => 'Hôm nay mình hơi đói rồi đó…';
  @override
  String get speechTired => 'Mình mệt quá… bớt chi một chút nha.';
  @override
  String get speechStarving => 'Mình đói lả rồi, cứu mình với!';

  // Danh muc mac dinh
  @override
  String get catFood => 'Ăn uống';
  @override
  String get catTransport => 'Di chuyển';
  @override
  String get catShopping => 'Mua sắm';
  @override
  String get catBills => 'Hoá đơn';
  @override
  String get catFun => 'Giải trí';
  @override
  String get catHealth => 'Sức khoẻ';
  @override
  String get catStudy => 'Học tập';

  // Loi chung
  @override
  String get loadFailed => 'Không tải được dữ liệu';
  @override
  String get checkNetwork => 'Kiểm tra kết nối mạng rồi thử lại.';
  @override
  String get serverTimeout =>
      'Máy chủ không phản hồi. Kiểm tra API đang chạy rồi thử lại.';
  @override
  String get sessionExpired => 'Phiên đăng nhập đã hết hạn. Hãy đăng nhập lại.';
  @override
  String get forbidden => 'Bạn không có quyền thực hiện thao tác này.';
  @override
  String get notFound => 'Không tìm thấy dữ liệu.';

  // Chuoi co tham so
  @override
  String screenComingSoon(String requirements) =>
      'Màn này sẽ làm ở đợt sau ($requirements).';
  @override
  String month(int month) => 'Tháng $month';
  @override
  String monthYear(DateTime m) => 'Tháng ${m.month}/${m.year}';
  @override
  String monthTitle(DateTime m) => 'Tháng ${m.month}, ${m.year}';
  @override
  String serverUnreachable(String url) =>
      'Không kết nối được máy chủ ($url). Kiểm tra API đang chạy và cùng mạng.';
  @override
  String serverError(int status) => 'Máy chủ gặp lỗi ($status). Thử lại sau.';
  @override
  String badRequest(int status) => 'Yêu cầu không hợp lệ ($status).';
  @override
  String photosFull(int max) => 'Khoản chi đã đủ $max ảnh';
  @override
  String maxPhotos(int max) => 'Tối đa $max ảnh mỗi khoản chi';
  @override
  String adjustLimitOf(String name) => 'Điều chỉnh hạn mức $name';
  @override
  String saveFailed(String error) => 'Không lưu được. $error';
  @override
  String loadFailedWith(String error) => 'Không tải được dữ liệu. $error';
  @override
  String limitLine(String amount) => 'Hạn mức: $amount';
  @override
  String spentLine(String amount) => 'Đã chi: $amount';
  @override
  String usedPercent(int percent) => 'đã dùng $percent%';
  @override
  String remainingLine(String amount) => 'Còn lại: $amount';
  @override
  String overLine(String amount) => 'Vượt: $amount';
  @override
  String calendarSummary(String total, int days) =>
      '$total · $days ngày có ảnh';
  @override
  String expenseCount(int count) => '$count khoản chi';
  @override
  String expenseSaved(String amount, String category) =>
      'Đã lưu $amount · $category';
  @override
  String alertOver(String name, int percent) => '$name đã vượt ($percent%)';
  @override
  String alertNear(String name, int percent) => '$name sắp hết ($percent%)';
  @override
  String cameraFailed(String code) => 'Không mở được camera ($code).';
  @override
  String captureFailed(String code) => 'Không chụp được ảnh ($code)';
  @override
  String photoCount(int count) => '$count ảnh';
  @override
  String deleteCategoryTitle(String name) => 'Xoá danh mục $name?';
  @override
  String deleteExpenseFailed(String error) =>
      'Không xoá được khoản chi. $error';
  @override
  String saveExpenseFailed(String error) => 'Không lưu được khoản chi. $error';
  @override
  String unreadableMessage(int count) =>
      'Khoản chi đã được lưu, nhưng $count ảnh bị hỏng hoặc có định dạng '
      'không hỗ trợ nên không tải lên. Bạn có thể thêm ảnh khác sau.';
  @override
  String uploadFailedMessage(int count) =>
      'Khoản chi đã được lưu, nhưng $count ảnh chưa tải lên được. '
      'Kiểm tra mạng rồi thử lại.';
  @override
  String savedPhotosNote(int count) =>
      'Đã lưu $count ảnh. Ảnh mới sẽ được thêm khi bấm Lưu.';
  @override
  String photosOf(int count, int max) => 'Ảnh ($count/$max)';
  @override
  String raisePet(String name) => 'Nuôi $name';
  @override
  String deletePhotoFailed(String error) => 'Không xoá được ảnh. $error';
  @override
  String searchMonth(DateTime m) => 'Tìm kiếm tháng ${m.month}/${m.year}';
  @override
  String searchSummary(int count, String total) =>
      '$count khoản chi • Tổng $total';
  @override
  String incomeAdded(String amount) => 'Đã thêm khoản thu $amount';
  @override
  String saveIncomeFailed(String error) => 'Không lưu được khoản thu. $error';
  @override
  String deleteIncomeFailed(String error) => 'Không xoá được khoản thu. $error';
  @override
  String statsLoadFailed(String error) => 'Không tải được thống kê. $error';
  @override
  String comparison(bool increased, String amount, String percent) =>
      '${increased ? 'Tăng' : 'Giảm'} $amount ($percent%) so với tháng trước.';
  @override
  String previousMonthTotal(String amount) => 'Tháng trước: $amount';
  @override
  String overspentIncome(String amount) =>
      'Tháng này đã chi nhiều hơn số đã thu $amount.';
  @override
  String chartDay(int day, String amount) => 'Ngày $day\n$amount';
  @override
  String chartLegend(String amount) =>
      'Đường gạch: mức chi mỗi ngày theo mục tiêu ($amount). '
      'Cột đỏ là ngày chi vượt mức này.';
  @override
  String saveGoalFailed(String error) => 'Không lưu được mục tiêu. $error';
  @override
  String monthGoalTitle(int month) => 'Mục tiêu chi tháng $month';
  @override
  String petLoadFailed(String error) => 'Không tải được bạn đồng hành. $error';
  @override
  String monthDaysLeft(int month, int days) => 'Tháng $month · còn $days ngày';
  @override
  String monthLastDay(int month) => 'Ngày cuối tháng $month';
  @override
  String pace(int percent) => 'nhịp $percent%';
  @override
  String monthGoal(int month) => 'Mục tiêu tháng $month';
  @override
  String overBy(String amount) => 'Đã vượt $amount';
  @override
  String leftForToday(String amount) => 'Còn $amount cho hôm nay';
  @override
  String dailyFromTomorrow(String amount) => 'Từ mai chi $amount/ngày';
  @override
  String goalLine(String amount) => 'Mục tiêu $amount';
  @override
  String spentShort(String amount) => 'Đã chi $amount';
  @override
  String todaySummary(int count, int photos) => '$count khoản · $photos ảnh';
}
