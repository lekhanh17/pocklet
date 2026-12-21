import 'expense.dart';

/// Nguon thu goi y tren form (nguoi dung chon mot o).
const incomeSources = ['Lương', 'Thưởng', 'Làm thêm', 'Được cho', 'Khác'];

/// Khoan thu (bang Incomes). Tach rieng khoi khoan chi: khong tinh vao
/// ngan sach, lich chi va nhip cua pet.
class Income {
  const Income({
    required this.id,
    required this.amount,
    required this.receivedAt,
    required this.source,
    this.note,
  });

  final int id;

  /// So nguyen VND, 1..1.000.000.000.
  final int amount;

  /// Gio local (server tra ve theo +07:00).
  final DateTime receivedAt;

  /// Vi du "Lương", "Thưởng".
  final String source;
  final String? note;

  factory Income.fromJson(Map<String, dynamic> json) {
    return Income(
      id: json['id'] as int,
      amount: (json['amount'] as num).toInt(),
      receivedAt: DateTime.parse(json['receivedAt'] as String).toLocal(),
      source: json['source'] as String,
      note: json['note'] as String?,
    );
  }
}

/// Du lieu form Them/Sua khoan thu, gui len POST/PUT /api/incomes.
class IncomeDraft {
  const IncomeDraft({
    required this.amount,
    required this.receivedAt,
    required this.source,
    this.note,
  });

  final int amount;
  final DateTime receivedAt;
  final String source;
  final String? note;

  Map<String, dynamic> toJson() => {
        'amount': amount,
        'receivedAt': isoWithOffset(receivedAt),
        'source': source,
        'note': note,
      };
}

/// Kiem tra truoc khi gui (dung chung cho ban API va ban mau).
void validateIncomeDraft(IncomeDraft draft, DateTime now) {
  if (draft.amount < 1 || draft.amount > maxExpenseAmount) {
    throw ArgumentError('Số tiền phải từ 1 đến 1.000.000.000 ₫');
  }
  if (draft.source.trim().isEmpty) {
    throw ArgumentError('Chọn nguồn thu');
  }
  if (draft.receivedAt.isAfter(now.add(const Duration(minutes: 1)))) {
    throw ArgumentError('Không chọn được thời điểm sau hiện tại');
  }
  final note = draft.note;
  if (note != null && note.length > 200) {
    throw ArgumentError('Ghi chú tối đa 200 ký tự');
  }
}