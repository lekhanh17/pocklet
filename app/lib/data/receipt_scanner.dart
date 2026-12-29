import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

import '../core/date_utils.dart';
import '../core/receipt_parser.dart';

/// Ket qua quet hoa don, truyen sang form Them khoan chi.
class ReceiptScan {
  const ReceiptScan({required this.photoPath, this.amount, this.date});

  /// Anh doc ra tong tien (khong co thi la anh dau tien): form danh dau san la hoa don.
  final String photoPath;

  /// Null la khong doc ra, nguoi dung tu nhap.
  final int? amount;
  final DateTime? date;
}

/// Doc cac doan chu tren mot anh. Test thay bang ham gia nen khong can dien thoai.
typedef PhotoTextReader = Future<List<OcrLine>> Function(String photoPath);

final photoTextReaderProvider =
    Provider<PhotoTextReader>((ref) => _readWithMlKit);

/// OCR chay ngay tren dien thoai: khong can mang, khong gui anh len server.
Future<List<OcrLine>> _readWithMlKit(String photoPath) async {
  final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
  try {
    final result =
        await recognizer.processImage(InputImage.fromFilePath(photoPath));
    return [
      for (final block in result.blocks)
        for (final line in block.lines) _toOcrLine(line),
    ];
  } finally {
    await recognizer.close();
  }
}

OcrLine _toOcrLine(TextLine line) {
  if (line.cornerPoints.length == 4) {
    return OcrLine(line.text, line.cornerPoints);
  }
  final box = line.boundingBox;
  return OcrLine.box(line.text, box.left, box.top, box.right, box.bottom);
}

/// FR-22: doc lan luot tung anh, dung lai khi da co tong tien.
/// Anh hong hoac may khong chay duoc OCR thi coi nhu khong doc ra.
Future<ReceiptScan> scanReceipt(
  PhotoTextReader readText,
  List<String> photoPaths, {
  DateTime? now,
}) async {
  final today = dateOnly(now ?? DateTime.now());
  DateTime? date;
  for (final path in photoPaths) {
    final ReceiptFields fields;
    try {
      final lines = await readText(path);
      fields = parseReceipt(lines, today: today);
      if (kDebugMode) {
        // Doc sai thi xem o day may doc ra chu gi. Ban release khong in.
        for (final row in joinRows(lines)) {
          debugPrint('OCR: $row');
        }
        debugPrint('OCR => tien: ${fields.amount}, ngay: ${fields.date}');
      }
    } catch (e) {
      debugPrint('Khong doc duoc chu tren anh $path: $e');
      continue;
    }
    date ??= fields.date;
    if (fields.amount != null) {
      return ReceiptScan(
        photoPath: path,
        amount: fields.amount,
        date: fields.date ?? date,
      );
    }
  }
  return ReceiptScan(photoPath: photoPaths.first, date: date);
}
