import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// Tetapan aplikasi: bahasa, tema, mata wang.
/// Disimpan lokal (Hive). Bila nak sync awan nanti, ganti ke cloud-backed.
class SettingsService {
  SettingsService._(this._box);
  static const String _boxName = 'settings';

  final Box<dynamic> _box;

  static Future<SettingsService> init() async {
    final box = await Hive.openBox(_boxName);
    return SettingsService._(box);
  }

  ThemeMode get themeMode {
    final v = _box.get('themeMode', defaultValue: 'system') as String;
    return ThemeMode.values.firstWhere(
      (e) => e.name == v,
      orElse: () => ThemeMode.system,
    );
  }

  Future<void> setThemeMode(ThemeMode mode) => _box.put('themeMode', mode.name);

  Locale get locale {
    final code = _box.get('locale', defaultValue: 'ms') as String;
    return Locale(code);
  }

  Future<void> setLocale(String code) => _box.put('locale', code);

  String get currencyCode {
    return _box.get('currencyCode', defaultValue: 'MYR') as String;
  }

  Future<void> setCurrencyCode(String code) => _box.put('currencyCode', code);

  /// Stok simbol mata wang sering guna. Boleh ditambah.
  static const Map<String, String> kCurrencies = {
    'MYR': 'RM',
    'USD': '\$',
    'SGD': 'S\$',
    'IDR': 'Rp',
    'BND': 'B\$',
    'THB': '฿',
    'GBP': '£',
    'EUR': '€',
  };

  static String symbolFor(String code) =>
      kCurrencies[code] ?? code;
}
