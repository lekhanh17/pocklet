import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';

/// Tam thoi cho cac chuc nang chua lam trong dot nay.
void showComingSoon(BuildContext context, String feature) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(tr.comingSoon(feature))));
}
