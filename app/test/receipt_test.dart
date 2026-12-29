// FR-22, BR-08: doc tong tien va ngay tu chu OCR tren hoa don.
// Khong can dien thoai: chu va vi tri duoc dua thang vao bo doc.

import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:pocklet/core/receipt_parser.dart';
import 'package:pocklet/data/receipt_scanner.dart';

final _today = DateTime(2026, 12, 29);

/// Hoa don sieu thi: nhan ben trai, so ben phai la hai doan chu roi nhau.
/// [tilt]: do nghieng (do) khi chup xeo.
List<OcrLine> _receipt({double tilt = 0}) {
  const rows = [
    ('SIÊU THỊ MẪU', ''),
    ('Ngày: 20/12/2026', '18:42'),
    ('Gạo 5kg', '185.000'),
    ('Mật ong rừng', '95.500'),
    ('Sữa tươi', '60.000'),
    ('Tổng số lượng:', '3'),
    ('TỔNG CỘNG:', '340.500'),
    ('Tiền mặt:', '500.000'),
    ('Tiền thừa:', '159.500'),
  ];
  final angle = tilt * math.pi / 180;
  math.Point<num> turn(num x, num y) => math.Point(
        x * math.cos(angle) - y * math.sin(angle),
        x * math.sin(angle) + y * math.cos(angle),
      );
  OcrLine at(String text, double left, double top) {
    final right = left + text.length * 16;
    return OcrLine(text, [
      turn(left, top),
      turn(right, top),
      turn(right, top + 28),
      turn(left, top + 28),
    ]);
  }

  return [
    // OCR tra het cot trai roi moi toi cot phai
    for (final (i, row) in rows.indexed) at(row.$1, 40, 40.0 + i * 38),
    for (final (i, row) in rows.indexed)
      if (row.$2.isNotEmpty) at(row.$2, 560, 40.0 + i * 38),
  ];
}

void main() {
  group('Gop dong theo vi tri', () {
    test('Nhan va so tien tach roi van ve cung mot dong', () {
      expect(joinRows(_receipt())[6], 'TỔNG CỘNG:  340.500');
    });

    test('Chup nghieng khong bi lech sang dong ben canh', () {
      for (final tilt in [-10.0, -4.0, 4.0, 10.0]) {
        final fields = parseReceipt(_receipt(tilt: tilt), today: _today);
        expect(fields.amount, 340500, reason: 'nghieng $tilt do');
        expect(fields.date, DateTime(2026, 12, 20));
      }
    });
  });

  group('Tong tien', () {
    void check(String name, int? amount, List<String> rows) =>
        test(name, () => expect(findTotal(rows), amount));

    check('Lay so lon nhat tren dong', 540000, ['TỔNG CỘNG (3 món) 540.000đ']);
    check('Bo dau khi so, ke ca dau sai', 540000, ['Tông công: 540,000']);
    check('Tieng Anh, co phan le', 59000, ['TOTAL 59,000.00']);
    check('OCR lac dau cach, nham 0 thanh O', 540000, ['TỔNG: 54O. OOO']);
    check('Thieu hoac thua chu so thi de trong', null, [
      'TỔNG CỘNG: 1.250.00',
      'TỔNG CỘNG: 540.0000',
    ]);
    check('Khong co dong tong', null, ['Mật ong 250.000', 'Cảm ơn']);

    check('Tru giam gia: lay so phai thanh toan', 540000, [
      'Tổng cộng: 600.000',
      'Giảm giá: 60.000',
      'Thanh toán: 540.000',
    ]);
    check('Khong lay tien khach dua', 540000, [
      'Tổng tiền hàng: 600.000',
      'Chiết khấu: 60.000',
      'Khách phải trả: 540.000',
      'Khách thanh toán: 600.000',
      'Tiền thừa: 60.000',
    ]);
    check('"Thanh toan" la tien khach dua thi lay tong', 540000, [
      'Tổng cộng: 540.000',
      'Thanh toán: 600.000',
      'Tiền thối lại: 60.000',
    ]);
    check('Hai so lech nhau khong ro ly do thi de trong', null, [
      'Tổng cộng: 540.000',
      'Thanh toán: 510.000',
    ]);

    check('Bo dong co chu tong nhung khong phai tien phai tra', 86500, [
      'TỔNG CÔNG TY MẪU 1500',
      'Lẩu tổng hợp 250.000',
      'Tổng tiền: 86.500',
      'Tổng tiền đã giảm: 20.000',
      'Tổng điểm: 12.540',
      'Tổng đài: 1900 1500',
    ]);
  });

  group('Ngay', () {
    void check(String name, DateTime? date, List<String> rows) =>
        test(name, () => expect(findDate(rows, _today), date));

    check('dd/MM/yyyy', DateTime(2026, 11, 17), ['Ngày: 17/11/2026 14:35']);
    check('Bo han dung va ky hoa don', DateTime(2026, 12, 5), [
      'HSD: 01/12/2026',
      'Từ 01/11/2026 đến 30/11/2026',
      'Ngày bán 05/12/2026',
    ]);
    for (final blurred in [
      'Ngày: 17/1l/2026',
      'Ngày: I7/11/2O26',
      'Ngày: 17/1 1/2026',
      'Ngày: 17 / 11 / 2 026 14:35',
      'Ngày: 17l11l2026',
      'Ngày: 17/112026',
      'Ngày: 1711112026',
      'Ngày: 17711/2026 8h30',
      'Ngáy 17112026',
      '17|11/2026',
    ]) {
      check('OCR doc nham "$blurred"', DateTime(2026, 11, 17), [blurred]);
    }
    check('Ma hoa don, so dien thoai, han dung doc nham thi khong lay', null, [
      'Số HĐ: 17112026',
      'MST 0317112026',
      'ĐT: 0917112026',
      'HSD: 17/1l/2026',
      'Hạn thanh toán: 17/1l/2026',
      'Ngày: 3l/11/2026',
    ]);
    check(
        'Ngay ro rang duoc uu tien hon ngay doc nham', DateTime(2026, 12, 5), [
      'Ngày: 17/1l/2026',
      '05/12/2026 18:42',
    ]);
    check('Ngay tuong lai, ngay khong co that thi de trong', null, [
      '30/12/2026',
      '30/02/2026',
    ]);
  });

  group('Quet nhieu anh', () {
    Future<List<OcrLine>> read(String path) async => switch (path) {
          'hong.jpg' => throw Exception('khong mo duoc anh'),
          'mon-an.jpg' => const [],
          _ => _receipt(),
        };

    test('Bo qua anh hong va anh khong phai hoa don', () async {
      final scan = await scanReceipt(
        read,
        ['hong.jpg', 'mon-an.jpg', 'hoa-don.jpg'],
        now: _today,
      );
      expect(scan.photoPath, 'hoa-don.jpg');
      expect(scan.amount, 340500);
      expect(scan.date, DateTime(2026, 12, 20));
    });

    test('Khong doc ra thi de trong, khong bao loi', () async {
      final scan = await scanReceipt(read, ['hong.jpg'], now: _today);
      expect(scan.photoPath, 'hong.jpg');
      expect(scan.amount, isNull);
      expect(scan.date, isNull);
    });
  });
}
