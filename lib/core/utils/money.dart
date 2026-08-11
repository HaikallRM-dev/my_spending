import 'package:intl/intl.dart';

import '../services/settings_service.dart';

/// Bina formatter duit ikut kod mata wang.
NumberFormat moneyFormatter(String currencyCode) {
  final symbol = SettingsService.symbolFor(currencyCode);
  // Intl tak kenal simbol bukan-ISO (RM, S$, dll), jadi guna simbol terus.
  return NumberFormat.currency(
    locale: 'en', // elak masalah locale untuk simbol kustom
    symbol: symbol,
    decimalDigits: 2,
  );
}

String formatMoney(double amount, String currencyCode) =>
    moneyFormatter(currencyCode).format(amount);
