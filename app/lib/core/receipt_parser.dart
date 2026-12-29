// Tim tong tien va ngay trong chu OCR doc duoc tren hoa don (FR-22, BR-08).
// Khong chac thi de trong cho nguoi dung nhap, khong doan.
// Thuan Dart, khong dung giao dien hay OCR nen chay duoc trong unit test.

import 'dart:math' as math;

import '../models/expense.dart';
import 'date_utils.dart';

/// Mot doan chu OCR doc duoc, kem vi tri tren anh.
class OcrLine {
  /// [corners]: 4 goc theo chieu doc chu (trai tren, phai tren, phai duoi, trai duoi).
  OcrLine(this.text, List<math.Point<num>> corners)
      : x = corners.fold<num>(0, (sum, p) => sum + p.x) / corners.length,
        y = corners.fold<num>(0, (sum, p) => sum + p.y) / corners.length,
        width = corners[0].distanceTo(corners[1]),
        height = corners[0].distanceTo(corners[3]),
        angle = math.atan2(
          corners[1].y - corners[0].y,
          corners[1].x - corners[0].x,
        );

  /// Doan chu nam ngang trong mot khung chu nhat.
  OcrLine.box(String text, num left, num top, num right, num bottom)
      : this(text, [
          math.Point(left, top),
          math.Point(right, top),
          math.Point(right, bottom),
          math.Point(left, bottom),
        ]);

  final String text;

  /// Tam cua doan chu.
  final double x;
  final double y;
  final double width;
  final double height;

  /// Do nghieng (radian). Anh chup hoi xeo thi khac 0.
  final double angle;
}

/// Nhung gi doc duoc tu hoa don. Null la khong doc ra.
typedef ReceiptFields = ({int? amount, DateTime? date});

ReceiptFields parseReceipt(List<OcrLine> lines, {required DateTime today}) {
  final rows = joinRows(lines);
  return (amount: findTotal(rows), date: findDate(rows, today));
}

// ---------------------------------------------------------------------------
// Buoc 1: gop cac doan chu nam ngang hang thanh tung dong
// ---------------------------------------------------------------------------

/// OCR hay tach nhan ("TONG CONG:") va so tien ("540.000") thanh hai doan roi nhau,
/// phai dua vao vi tri de biet chung cung mot dong. Tra ve cac dong tu tren xuong.
List<String> joinRows(List<OcrLine> lines) {
  final tilt = _tiltOf(lines);
  // Giay cong hoac chup xeo thi moi cho nghieng mot kieu: do rieng quanh tung doan
  final tilts = {
    for (final line in lines)
      line: _tiltOf([
        for (final other in lines)
          if (math.max((other.x - line.x).abs(), (other.y - line.y).abs()) <
              line.height * 8)
            other,
      ]),
  };

  final rows = <List<OcrLine>>[];
  final topDown = [...lines]
    ..sort((a, b) => _depth(a, tilt).compareTo(_depth(b, tilt)));
  for (final line in topDown) {
    List<OcrLine>? sameRow;
    var smallest = double.infinity;
    for (final row in rows) {
      final closest = row.reduce(
        (a, b) => (a.x - line.x).abs() < (b.x - line.x).abs() ? a : b,
      );
      final between = (tilts[line]! + tilts[closest]!) / 2;
      final gap = (_depth(line, between) - _depth(closest, between)).abs();
      // Cung dong khi tam cua chu nho nam trong be cao cua chu lon
      if (gap <= math.max(line.height, closest.height) / 2 && gap < smallest) {
        sameRow = row;
        smallest = gap;
      }
    }
    sameRow == null ? rows.add([line]) : sameRow.add(line);
  }

  double along(OcrLine l) => l.x * math.cos(tilt) + l.y * math.sin(tilt);
  return [
    for (final row in rows)
      // Cach nhau 2 dau cach de so cua hai doan khac nhau khong bi doc dinh lien
      (row..sort((a, b) => along(a).compareTo(along(b))))
          .map((l) => l.text)
          .join('  '),
  ];
}

/// Khoang cach tu mep tren cua anh, do vuong goc voi chieu chu.
double _depth(OcrLine line, double tilt) =>
    line.y * math.cos(tilt) - line.x * math.sin(tilt);

/// Do nghieng chung: trung vi, doan cang dai cang dang tin.
double _tiltOf(List<OcrLine> lines) {
  final sorted = [...lines]..sort((a, b) => a.angle.compareTo(b.angle));
  var rest = sorted.fold<double>(0, (sum, l) => sum + l.width) / 2;
  for (final line in sorted) {
    rest -= line.width;
    if (rest <= 0) return line.angle;
  }
  return 0;
}

// ---------------------------------------------------------------------------
// Buoc 2: tong tien
// ---------------------------------------------------------------------------

// Cac mau duoi day so tren chu hoa da bo dau. T[O06]NG: OCR hay doc nham "Ổ" thanh 0, 6.

final _total = RegExp(r'\bT[O06]NG|T[O0]TAL');

/// So khach phai tra, da tru giam gia.
final _payable = RegExp(r'THANH\s*T[O0]AN|PHAI\s*TRA|CAN\s*TRA');

/// Tam tinh, chua tru giam gia hoac chua cong thue.
final _subtotal = RegExp(
  r'TIEN\s*HANG|TAM\s*TINH|SUB\W*T[O0]TAL|TRUOC\s*THUE'
  r'|CHUA\s*(CO|GOM|BAO|TINH|THUE|VAT)',
);

/// Tien duoc giam. "Tong sau giam gia" thi van la tong.
final _discount = RegExp(
  r'(?<!SAU\s*)(GIAM|CHIET\s*KHAU|KHUYEN\s*MAI)'
  r'|TIET\s*KIEM|VOUCHER|DISCOUNT|SAVING',
);

/// Tien thoi lai cho khach.
final _change = RegExp(
  r'TIEN\s*TH(U\w?A|O\w?I)\b|(TH\w{1,3}|TRA)\s*LAI|CHANGE',
);

final _tax = RegExp(r'THUE|\bVAT\b|GTGT|\bTAX\b');
final _taxIncluded = RegExp(
  r'GOM|INCL|SAU\s*THUE|(CO|CA|DA)\s*(THUE|VAT|GTGT)',
);

/// Co chu "tong" hoac "thanh toan" nhung khong phai so tien phai tra.
final _unrelated = RegExp(
  r'^\W*(HOA\s*DON|PHIEU)' // ten hoa don
  r'|KHACH\s*(DUA|TRA|THANH)|TIEN\s*MAT|CASH' // tien khach dua
  r'|T[O06]NG\s*(DAI|HOP|CONG\s*TY)|HOTLINE' // tong dai, tong cong ty
  r'|LUONG|\bQTY\b|ITEM|KWH' // so luong, khoi luong
  r'|DIEM|POINT|TICH\s*LUY|SO\s*DU\b|\bNO\b' // tich diem, cong no
  r'|\bMA\b|\bSTK\b|TAI\s*KHOAN', // ma giao dich
);

enum _RowKind { grandTotal, payable, total, subtotal, discount, change, other }

_RowKind _kindOf(String row) {
  final isTotal = _total.hasMatch(row);
  final isPayable = _payable.hasMatch(row);
  if (_change.hasMatch(row)) return _RowKind.change;
  if (_discount.hasMatch(row)) return _RowKind.discount;
  if (!isTotal && !isPayable) return _RowKind.other;
  if (_subtotal.hasMatch(row)) return _RowKind.subtotal;
  if (_unrelated.hasMatch(row)) return _RowKind.other;
  if (_tax.hasMatch(row) && !_taxIncluded.hasMatch(row)) return _RowKind.other;
  if (isTotal && isPayable) return _RowKind.grandTotal;
  return isTotal ? _RowKind.total : _RowKind.payable;
}

/// BR-08: tim dong co "tong", "thanh toan" hoac "total", lay so lon nhat tren dong do.
/// Nhieu dong cung co thi uu tien "tong thanh toan", "thanh toan", roi moi den "tong".
int? findTotal(List<String> rows) {
  final amounts = <_RowKind, List<int>>{};
  final kinds = <_RowKind>{};
  for (final row in rows.map(plainText)) {
    final kind = _kindOf(row);
    kinds.add(kind);
    final amount = _largestAmount(row);
    if (amount != null) (amounts[kind] ??= []).add(amount);
  }

  // Co dong nay ma doc khong ra so thi de trong, khong lay tam dong khac
  if (kinds.contains(_RowKind.grandTotal)) {
    return amounts[_RowKind.grandTotal]?.last;
  }

  // Sau dong "Thanh toan" dau tien la cach tra (the, vi...).
  // "Tong tien" chua giam gia nam tren, "Tong cong" nam duoi.
  final payable = amounts[_RowKind.payable]?.first;
  final total = amounts[_RowKind.total]?.last;
  final change = amounts[_RowKind.change]?.last;
  final others = {...?amounts[_RowKind.other], ...?amounts[_RowKind.discount]};

  if (payable != null && payable != total) {
    // Co noi in "Thanh toan" la tien khach dua: tru tien thoi moi ra tong
    if (change != null && payable > (total ?? 0)) {
      if (payable - change == total) return total;
      if (!others.contains(payable + change)) return null;
    }
    // Lech voi "Tong" ma khong co dong giam gia, thue, phi nao khop: co so bi doc sai
    if (total != null) {
      final gap = (payable - total).abs();
      final explained = gap < _minAmount ||
          others.contains(gap) ||
          others.any((amount) => others.contains((gap - amount).abs()));
      if (!explained) return null;
    }
  }
  if (payable != null || total != null) return payable ?? total;

  // Chi con "Tong tien hang": khong dung khi co giam gia hoac dong tong doc khong ra so
  final unsure =
      kinds.contains(_RowKind.total) || kinds.contains(_RowKind.discount);
  return unsure ? null : amounts[_RowKind.subtotal]?.last;
}

/// Nho hon thi thuong la so luong mon, khong phai tien.
const _minAmount = 1000;

/// So tien viet dang 540.000, 540,000, 540,000.00, 540 000 hoac 540000.
/// So dinh vao chu, vao so khac hoac thieu chu so ("540.00", "1.250.00") thi bo.
final _amount = RegExp(
  r'(?<![A-CE-Z\d/#*]|\d[.,])'
  r'([1-9]\d{0,2}([.,])\d{3}(?:\2\d{3}){0,2}|(?<!\d )[1-9]\d{0,2} 000|[1-9]\d{3,6})'
  r'(?:(?!\2)[.,]00)?'
  r'(?![\d%]|[.,]\d|[A-CE-UW-Z]|\s*(?:KG|GR?|GAM|KWH|M[23]|ML|L|LIT|DIEM)\b)',
);

int? _largestAmount(String row) {
  final text = row
      // "540.OOO" la 540.000
      .replaceAllMapped(
        RegExp(r'(?<=\d|[.,] ?)O+(?=[\dO.,\sDV]|$)'),
        (m) => '0' * m[0]!.length,
      )
      // "540. 000" la 540.000
      .replaceAllMapped(
        RegExp(r'(\d) ?([.,]) ?(?=\d{3}(?!\d))'),
        (m) => '${m[1]}${m[2]}',
      );

  int? largest;
  for (final match in _amount.allMatches(text)) {
    final written = match[1]!;
    final digits = written.replaceAll(RegExp(r'\D'), '');
    final value = int.parse(digits);
    if (value < _minAmount || value > maxExpenseAmount) continue;
    // Khong co dau ngan nghin: chi nhan so tron, tranh nham so hoa don, so dien thoai
    if (written == digits && value % 500 != 0) continue;
    if (largest == null || value > largest) largest = value;
  }
  return largest;
}

// ---------------------------------------------------------------------------
// Buoc 3: ngay
// ---------------------------------------------------------------------------

final _date = RegExp(
  r'(?<!\d)(\d{1,2}) ?([/.\-]) ?(\d{1,2}) ?\2 ?(\d{4})'
  r'(?=\D|$|\d{1,2}:\d{2})', // gio co the dinh lien: "20/12/202618:42"
);

/// Ngay bi OCR doc nham (dung tren chu da qua [_repairDigits]): dau "/" thanh chu cai,
/// thanh so 1, so 7 hoac mat han. Chi nhan nam 20xx va du 2 chu so ngay, thang.
final _blurredDate = RegExp(
  r'(?<!\d)([0-3]\d)(?:\D|[17])?(0[1-9]|1[0-2])(?:\D|[17])?(20\d{2})'
  r'(?=\D|$|\d{1,2}[:H]\d{2})',
);

final _dateLabel = RegExp(r'NG[AO]Y|DATE|TIME|THOI\s*GIAN');

/// Bo dau cach va tra lai chu so OCR hay doc nham: I, L, | la 1; O la 0.
String _repairDigits(String row) => row
    .replaceAll(' ', '')
    .replaceAll(RegExp(r'[IL|!]'), '1')
    .replaceAll('O', '0');

/// Han dung, han nop, thoi gian khuyen mai: khong phai ngay mua.
final _otherDate = RegExp(
  r'HSD|NSX|EXP|HAN\s*(SU|DUNG|NOP|THANH|TT)|(TU|DEN|TRUOC)\s*(NGAY|\d)',
);

/// BR-08: ngay theo mau dd/MM/yyyy (nhan ca dau - va dau cham), lay ngay dau tien hop le.
/// Ngay tuong lai (BR-02) hoac cu hon muc form cho chon thi bo.
DateTime? findDate(List<String> rows, DateTime today) {
  final plain = rows.map(plainText).toList();
  return _firstDate(
          plain,
          today,
          (row) => [
                for (final m in _date.allMatches(row)) (m[1]!, m[3]!, m[4]!),
              ]) ??
      // Khong co ngay nao ro rang moi thu doc cac ngay bi nham
      _firstDate(
          plain,
          today,
          (row) => [
                for (final m in _blurredDate.allMatches(_repairDigits(row)))
                  // Day so khong co dau "/" va khong co chu "ngay" de la ma hoa don
                  if (m[0]!.contains('/') || _dateLabel.hasMatch(row))
                    (m[1]!, m[2]!, m[3]!),
              ]);
}

DateTime? _firstDate(
  List<String> rows,
  DateTime today,
  List<(String, String, String)> Function(String row) datesIn,
) {
  for (final row in rows) {
    final dates = datesIn(row);
    // Hai ngay tren mot dong la khoang thoi gian, vi du ky hoa don
    if (dates.length != 1 || _otherDate.hasMatch(row)) continue;

    final day = int.parse(dates.single.$1);
    final month = int.parse(dates.single.$2);
    final date = DateTime(int.parse(dates.single.$3), month, day);
    // DateTime(2026, 2, 30) tu nhay sang 02/03: ngay khong co that
    if (date.day != day || date.month != month) continue;
    if (date.isAfter(today) || date.isBefore(earliestSpentDate(today))) {
      continue;
    }
    return date;
  }
  return null;
}

// ---------------------------------------------------------------------------
// Bo dau
// ---------------------------------------------------------------------------

const _accented = {
  'A': 'ÀÁẢÃẠĂẰẮẲẴẶÂẦẤẨẪẬÄÅ',
  'D': 'Đ₫',
  'E': 'ÈÉẺẼẸÊỀẾỂỄỆË',
  'I': 'ÌÍỈĨỊÏ',
  'O': 'ÒÓỎÕỌÔỒỐỔỖỘƠỜỚỞỠỢÖŐ',
  'U': 'ÙÚỦŨỤƯỪỨỬỮỰÜŰ',
  'Y': 'ỲÝỶỸỴ',
};

final _plainLetter = {
  for (final entry in _accented.entries)
    for (final letter in entry.value.split('')) letter: entry.key,
};

/// Viet hoa va bo dau: "Tổng cộng" thanh "TONG CONG". Dau OCR hay doc sai nen khong tin.
String plainText(String text) => text
    .toUpperCase()
    // Dau viet roi (Unicode to hop)
    .replaceAll(RegExp('[\u0300-\u036f]'), '')
    .split('')
    .map((letter) => _plainLetter[letter] ?? letter)
    .join();
