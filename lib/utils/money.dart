// File path: lib/utils/money.dart
//
// Money util = format duit ikut kod mata wang (MYR, USD, SGD, ...).
// Ganti hardcode "RM" yang ada kat A dengan simbol yang betul.

class Money {
  static const Map<String, String> _symbols = {
    'MYR': 'RM',
    'USD': '\$',
    'SGD': 'S\$',
    'IDR': 'Rp',
    'BND': 'B\$',
    'THB': '฿',
    'GBP': '£',
    'EUR': '€',
  };

  /// Simbol untuk kod mata wang. Kalau tak dikenali, guna kod tu sendiri.
  static String symbol(String code) => _symbols[code] ?? code;

  /// Format jumlah ikut kod: contoh 12.5 + 'MYR' -> "RM12.50".
  static String format(double amount, String code) {
    final s = symbol(code);
    return '$s${amount.toStringAsFixed(2)}';
  }

  /// Senarai kod mata wang yang disokong (untuk dropdown settings).
  static const List<String> supported = [
    'MYR',
    'USD',
    'SGD',
    'IDR',
    'BND',
    'THB',
    'GBP',
    'EUR',
  ];
}
