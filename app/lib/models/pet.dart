import '../core/date_utils.dart';
import '../l10n/app_strings.dart';
import 'budget.dart';

/// Ban dong hanh nguoi dung chon luc mo app lan dau.
enum PetKind {
  pig,
  cat,
  dog;

  String get label => switch (this) {
        PetKind.pig => tr.petPig,
        PetKind.cat => tr.petCat,
        PetKind.dog => tr.petDog,
      };
}

/// Trang thai cua pet theo nhip chi trong thang.
enum PetMood {
  /// Chua dat muc tieu thang.
  unknown(0.9, 0.88),

  /// Nhip chi <= 80%.
  chubby(1.0, 1.0),

  /// 80% < nhip <= 100%.
  healthy(0.9, 0.88),

  /// 100% < nhip <= 120%.
  thin(0.8, 0.76),

  /// 120% < nhip <= 150%.
  tired(0.7, 0.64),

  /// Nhip > 150% hoac da vuot muc tieu ca thang.
  starving(0.6, 0.54);

  const PetMood(this.scale, this.bodyWidth);

  /// Kich thuoc tong the (1 = to nhat).
  final double scale;

  /// Do beo cua than (1 = tron nhat).
  final double bodyWidth;

  String get label => switch (this) {
        PetMood.unknown => tr.moodUnknown,
        PetMood.chubby => tr.moodChubby,
        PetMood.healthy => tr.moodHealthy,
        PetMood.thin => tr.moodThin,
        PetMood.tired => tr.moodTired,
        PetMood.starving => tr.moodStarving,
      };

  /// Cau pet noi trong bong bong.
  String get speech => switch (this) {
        PetMood.unknown => tr.speechUnknown,
        PetMood.chubby => tr.speechChubby,
        PetMood.healthy => tr.speechHealthy,
        PetMood.thin => tr.speechThin,
        PetMood.tired => tr.speechTired,
        PetMood.starving => tr.speechStarving,
      };
}

/// Ket qua tinh trang thai pet.
class PetStatus {
  const PetStatus({required this.mood, this.pace});

  final PetMood mood;

  /// Nhip chi: da chi / so nen chi den hom nay. Null neu chua co muc tieu.
  final double? pace;

  int? get pacePercent => pace == null ? null : (pace! * 100).round();
}

/// Nhip chi = da chi / (muc tieu x so ngay da qua / so ngay trong thang).
/// Do theo nhip (khong theo so tien da chi) de cuoi thang pet van khoe
/// neu nguoi dung chi dung ke hoach.
PetStatus petStatusFor(BudgetOverview overview, DateTime today) {
  final total = overview.total;
  if (total == null || total.limit <= 0) {
    return const PetStatus(mood: PetMood.unknown);
  }

  final days = daysInMonth(overview.month.year, overview.month.month);
  final isCurrentMonth = monthOf(today) == overview.month;
  // Thang da qua: tinh ca thang. Thang hien tai: tinh ca hom nay.
  final elapsed = isCurrentMonth ? today.day : days;
  final expected = total.limit * elapsed / days;
  final pace = expected <= 0 ? 0.0 : total.spent / expected;

  final PetMood mood;
  if (total.spent > total.limit || pace > 1.5) {
    mood = PetMood.starving;
  } else if (pace > 1.2) {
    mood = PetMood.tired;
  } else if (pace > 1.0) {
    mood = PetMood.thin;
  } else if (pace > 0.8) {
    mood = PetMood.healthy;
  } else {
    mood = PetMood.chubby;
  }
  return PetStatus(mood: mood, pace: pace);
}
