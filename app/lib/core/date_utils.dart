// Cac ham xu ly ngay thang. Ngay cua khoan chi tinh theo gio Viet Nam (BR-02);
// app chay tren dien thoai o Viet Nam nen dung gio local.

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

DateTime monthOf(DateTime d) => DateTime(d.year, d.month);

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

int daysInMonth(int year, int month) => DateTime(year, month + 1, 0).day;

/// Ngay som nhat chon duoc cho khoan chi: dau nam ngoai.
DateTime earliestSpentDate(DateTime today) => DateTime(today.year - 1);

/// firstDate cho showDatePicker. Ngay dang chon ma nam truoc firstDate thi hop chon
/// ngay bao loi, khong mo: sua khoan cu, hoac them khoan thu cho thang cach day hon mot nam.
DateTime firstPickable(DateTime selected, DateTime earliest) =>
    selected.isBefore(earliest) ? dateOnly(selected) : earliest;
