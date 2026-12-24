import 'dart:ui' show TextDirection;

import '../l10n/app_strings.dart';

// Dinh dang hien thi theo BR-01 (tien) va ngon ngu dang chon (ngay gio).

/// 45000 -> "45.000" (dau cham ngan nghin, BR-01), tieng Anh la "45,000"
String formatGrouped(num amount) {
  final digits = amount.round().abs().toString();
  final buf = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buf.write(tr.groupSeparator);
    buf.write(digits[i]);
  }
  return '${amount < 0 ? '-' : ''}$buf';
}

/// 45000 -> "45.000 ₫"
String formatVnd(num amount) => tr.currencySymbolFirst
    ? '₫${formatGrouped(amount)}'
    : '${formatGrouped(amount)} ₫';

/// Hang [so lon, ₫] tren cac man nhap tien: tieng Anh dao thanh [₫, so lon].
/// Chi dao thu tu o con trong Row, chu ben trong tung Text khong bi anh huong.
TextDirection get amountRowDirection =>
    tr.currencySymbolFirst ? TextDirection.rtl : TextDirection.ltr;

/// Viet gon tren o lich: duoi 1 trieu la "180k", tu 1 trieu la "1,2tr" (tieng Anh "1.2M").
String formatShort(num amount) {
  if (amount <= 0) return '0';
  // Duoi 1.000 giu nguyen so: 500 ₫ khong duoc hien thanh "1k" hay "0k"
  if (amount < 1000) return '${amount.round()}';
  final k = (amount / 1000).round();
  if (k < 1000) return '${k}k';
  var millions = (amount / 1000000).toStringAsFixed(1);
  if (millions.endsWith('.0')) {
    millions = millions.substring(0, millions.length - 2);
  }
  return '${millions.replaceAll('.', tr.decimalSeparator)}${tr.millionSuffix}';
}

String _two(int n) => n.toString().padLeft(2, '0');

String weekdayName(DateTime d) => tr.weekdayNames[d.weekday - 1];

String weekdayShort(DateTime d) => tr.weekdayShortNames[d.weekday - 1];

/// "17/11"
String formatDayMonth(DateTime d) => '${_two(d.day)}/${_two(d.month)}';

/// "Thứ Ba, 17/11"
String formatFullDay(DateTime d) => '${weekdayName(d)}, ${formatDayMonth(d)}';

/// "07:40"
String formatTime(DateTime d) => '${_two(d.hour)}:${_two(d.minute)}';

/// "Tháng 11, 2026"
String formatMonth(DateTime m) => tr.monthTitle(m);

/// Chu cai dau cua ten hien thi, dung cho nut Tai khoan.
String initialOf(String name) {
  final t = name.trim();
  // Lay theo rune (khong theo don vi UTF-16) de ten bat dau bang emoji khong bi cat doi
  return t.isEmpty ? '?' : String.fromCharCode(t.runes.first).toUpperCase();
}
