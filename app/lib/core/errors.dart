import 'package:flutter/foundation.dart';

import '../l10n/app_strings.dart';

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
/// - ArgumentError: loi kiem tra du lieu, da viet san theo ngon ngu dang chon (vi du
///   "Số tiền phải từ 1 đến 1.000.000.000 ₫") nen hien nguyen van.
/// - ApiException: loi mang, hoac thong bao cua server (tieng Viet, doi theo ngon ngu dang chon).
/// - Loi khac (loi lap trinh): ban release chi hien cau chung,
///   khong lo chi tiet ky thuat; ban debug hien day du de de sua.
String friendlyError(Object error) {
  if (error is ArgumentError && error.message is String) {
    return error.message as String;
  }
  if (error is ApiException) return tr.serverMessage(error.message);
  return kDebugMode ? '$error' : tr.checkNetwork;
}