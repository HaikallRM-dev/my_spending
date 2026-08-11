import 'package:flutter/material.dart';

/// Localization ringkas (tanpa codegen). Ada ms + en.
/// Guna: final t = L(ref.watch(localeProvider));
///       t.tr('balance');
class L {
  L(this.locale);
  final Locale locale;

  static const Map<String, Map<String, String>> _strings = {
    'appName': {'ms': 'My Spending', 'en': 'My Spending'},
    'home': {'ms': 'Utama', 'en': 'Home'},
    'groups': {'ms': 'Kumpulan', 'en': 'Groups'},
    'settings': {'ms': 'Tetapan', 'en': 'Settings'},
    'balance': {'ms': 'Baki', 'en': 'Balance'},
    'income': {'ms': 'Masuk', 'en': 'Income'},
    'expense': {'ms': 'Keluar', 'en': 'Expense'},
    'add': {'ms': 'Tambah', 'en': 'Add'},
    'addTransaction': {'ms': 'Tambah Transaksi', 'en': 'Add Transaction'},
    'editTransaction': {'ms': 'Edit Transaksi', 'en': 'Edit Transaction'},
    'category': {'ms': 'Kategori', 'en': 'Category'},
    'amount': {'ms': 'Jumlah', 'en': 'Amount'},
    'date': {'ms': 'Tarikh', 'en': 'Date'},
    'note': {'ms': 'Nota', 'en': 'Note'},
    'save': {'ms': 'Simpan', 'en': 'Save'},
    'edit': {'ms': 'Edit', 'en': 'Edit'},
    'delete': {'ms': 'Padam', 'en': 'Delete'},
    'cancel': {'ms': 'Batal', 'en': 'Cancel'},
    'confirmDelete': {'ms': 'Padam rekod ini?', 'en': 'Delete this record?'},
    'language': {'ms': 'Bahasa', 'en': 'Language'},
    'theme': {'ms': 'Tema', 'en': 'Theme'},
    'dark': {'ms': 'Gelap', 'en': 'Dark'},
    'light': {'ms': 'Cerah', 'en': 'Light'},
    'system': {'ms': 'Sistem', 'en': 'System'},
    'currency': {'ms': 'Mata Wang', 'en': 'Currency'},
    'personal': {'ms': 'Peribadi', 'en': 'Personal'},
    'bills': {'ms': 'Bil', 'en': 'Bills'},
    'expenses': {'ms': 'Perbelanjaan', 'en': 'Expenses'},
    'newGroup': {'ms': 'Kumpulan Baharu', 'en': 'New Group'},
    'groupName': {'ms': 'Nama kumpulan', 'en': 'Group name'},
    'description': {'ms': 'Keterangan', 'en': 'Description'},
    'members': {'ms': 'Ahli', 'en': 'Members'},
    'noTransactions': {'ms': 'Tiada transaksi lagi.', 'en': 'No transactions yet.'},
    'noGroups': {'ms': 'Tiada kumpulan lagi.', 'en': 'No groups yet.'},
    'month': {'ms': 'Bulan', 'en': 'Month'},
    'byCategory': {'ms': 'Mengikut kategori', 'en': 'By category'},
    'trend': {'ms': 'Aliran 6 bulan', 'en': '6-month trend'},
    'addToGroup': {'ms': 'Tambah ke kumpulan', 'en': 'Add to group'},
    'totalBills': {'ms': 'Jumlah bil', 'en': 'Total bills'},
    'totalExpenses': {'ms': 'Jumlah perbelanjaan', 'en': 'Total expenses'},
    'subscription': {'ms': 'Langganan', 'en': 'Subscription'},
  };

  String tr(String key) {
    final map = _strings[key];
    if (map == null) return key;
    return map[locale.languageCode] ?? map['en'] ?? key;
  }
}
