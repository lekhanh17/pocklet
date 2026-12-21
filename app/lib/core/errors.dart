import 'package:flutter/foundation.dart';

/// Loi tra ve tu API
class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;

  /// Ma HTTP; null khi khong ket noi duoc may chu.
  final int? statusCode;

  bool get isUnauthorized => statusCode == 401;

  @override
  String toString() => message;
}

/// Cau bao loi cho nguoi dung.
/// - ArgumentError: loi kiem tra du lieu, da viet san bang tieng Viet (vi du
///   "Số tiền phải từ 1 đến 1.000.000.000 ₫") nen hien nguyen van.
/// - ApiException: thong bao cua server (ProblemDetails) hoac loi mang, cung hien nguyen van.
/// - Loi khac (loi lap trinh): ban release chi hien cau chung,
///   khong lo chi tiet ky thuat; ban debug hien day du de de sua.
String friendlyError(Object error) {
  if (error is ArgumentError && error.message is String) {
    return error.message as String;
  }
  if (error is ApiException) return error.message;
  return kDebugMode ? '$error' : 'Kiểm tra kết nối mạng rồi thử lại.';
}