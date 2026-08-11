// File path: lib/services/settings_service.dart
//
// SettingsService = simpan tetapan app (bahasa, tema, mata wang default)
// guna SharedPreferences. Data kekal bila app ditutup.

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsService {
  static const String _localeKey = 'locale'; // 'ms' | 'en'
  static const String _themeKey = 'themeMode'; // 'system' | 'light' | 'dark'
  static const String _currencyKey = 'defaultCurrency'; // 'MYR' etc.

  final SharedPreferences _prefs;

  SettingsService._(this._prefs);

  static Future<SettingsService> init() async {
    final prefs = await SharedPreferences.getInstance();
    return SettingsService._(prefs);
  }

  // ---- Bahasa ----
  Locale get locale {
    final code = _prefs.getString(_localeKey);
    if (code == 'en') return const Locale('en');
    return const Locale('ms'); // default BM
  }

  Future<void> setLocale(Locale locale) async {
    await _prefs.setString(_localeKey, locale.languageCode);
  }

  // ---- Tema ----
  ThemeMode get themeMode {
    final v = _prefs.getString(_themeKey);
    if (v == 'light') return ThemeMode.light;
    if (v == 'dark') return ThemeMode.dark;
    return ThemeMode.system;
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    final v = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      _ => 'system',
    };
    await _prefs.setString(_themeKey, v);
  }

  // ---- Mata wang default ----
  String get defaultCurrency => _prefs.getString(_currencyKey) ?? 'MYR';

  Future<void> setDefaultCurrency(String code) async {
    await _prefs.setString(_currencyKey, code);
  }
}
