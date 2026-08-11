// File path: lib/database_helper.dart
//
// DatabaseHelper = "pegawai arkib" app kita.
// Dia yang buka database SQLite, buat table, dan simpan/baca data.
// Guna pattern "singleton" — satu je instance sepanjang app jalan.

import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'models/group.dart';
import 'models/transaction.dart';

class DatabaseHelper {
  // Singleton: pastikan satu je connection ke database.
  static final DatabaseHelper instance = DatabaseHelper._init();

  DatabaseHelper._init();

  // Setup factory betul untuk web. Panggil dari main() SEBELUM guna DB.
  static void setupDatabaseFactory() {
    if (kIsWeb) {
      // Web guna WASM version (sqflite tak support web terus).
      databaseFactory = databaseFactoryFfiWeb;
    }
  }

  // Getter untuk dapatkan database. Kalau belum wujud, cipta.
  Future<Database> get database async {
    final dbPath = await _dbPath();
    return await openDatabase(dbPath, version: 1, onCreate: _createDB);
  }

  // Tentukan path database ikut platform.
  Future<String> _dbPath() async {
    if (kIsWeb) {
      // Web: nama fail ringkas, WASM simpan dalam indexeddb browser.
      return 'my_spending.db';
    }
    final dir = await getApplicationDocumentsDirectory();
    return join(dir.path, 'my_spending.db');
  }

  // Buat table bila database pertama kali dicipta.
  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE groups (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        currency TEXT NOT NULL,
        role TEXT NOT NULL,
        category TEXT NOT NULL,
        type TEXT NOT NULL,
        archived INTEGER NOT NULL,
        colorValue INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        groupId INTEGER NOT NULL,
        title TEXT NOT NULL,
        amount REAL NOT NULL,
        category TEXT NOT NULL,
        dateMillis INTEGER NOT NULL,
        FOREIGN KEY (groupId) REFERENCES groups (id) ON DELETE CASCADE
      )
    ''');
  }

  // ---------- GROUP operations ----------

  Future<int> insertGroup(Group group) async {
    final db = await database;
    return await db.insert('groups', group.toMap());
  }

  Future<List<Group>> getAllGroups() async {
    final db = await database;
    final maps = await db.query('groups', orderBy: 'id DESC');
    return maps.map((m) => Group.fromMap(m)).toList();
  }

  Future<int> deleteGroup(int id) async {
    final db = await database;
    // Transaksi bawah group ni pun akan terpadam (ON DELETE CASCADE).
    return await db.delete('groups', where: 'id = ?', whereArgs: [id]);
  }

  // ---------- TRANSACTION operations ----------

  Future<int> insertTransaction(ExpenseTransaction tx) async {
    final db = await database;
    return await db.insert('transactions', tx.toMap());
  }

  // Kemaskini transaksi sedia ada (untuk tap-to-edit).
  Future<int> updateTransaction(ExpenseTransaction tx) async {
    final db = await database;
    return await db.update('transactions', tx.toMap(),
        where: 'id = ?', whereArgs: [tx.id]);
  }

  // Padam satu transaksi ikut id.
  Future<int> deleteTransaction(int id) async {
    final db = await database;
    return await db.delete('transactions', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<ExpenseTransaction>> getTransactionsForGroup(int groupId) async {
    final db = await database;
    final maps = await db.query(
      'transactions',
      where: 'groupId = ?',
      whereArgs: [groupId],
      orderBy: 'dateMillis DESC',
    );
    return maps.map((m) => ExpenseTransaction.fromMap(m)).toList();
  }

  // ---------- PERSONAL DASHBOARD (aggregate semua group) ----------

  // Semua transaksi dari semua group (untuk dashboard personal).
  Future<List<ExpenseTransaction>> getAllTransactions() async {
    final db = await database;
    final maps = await db.query(
      'transactions',
      orderBy: 'dateMillis DESC',
    );
    return maps.map((m) => ExpenseTransaction.fromMap(m)).toList();
  }

  // Jumlah total perbelanjaan semua group untuk satu bulan.
  Future<double> getMonthlyTotalAll(DateTime month) async {
    final db = await database;
    final start =
        DateTime(month.year, month.month, 1).millisecondsSinceEpoch;
    final end = DateTime(month.year, month.month + 1, 1)
        .subtract(const Duration(milliseconds: 1))
        .millisecondsSinceEpoch;
    final result = await db.rawQuery(
      'SELECT SUM(amount) as total FROM transactions '
      'WHERE dateMillis >= ? AND dateMillis <= ?',
      [start, end],
    );
    final total = result.first['total'];
    if (total == null) return 0.0;
    return (total as num).toDouble();
  }

  // Kira jumlah total perbelanjaan untuk satu group.
  Future<double> getTotalForGroup(int groupId) async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT SUM(amount) as total FROM transactions WHERE groupId = ?',
      [groupId],
    );
    final total = result.first['total'];
    if (total == null) return 0.0;
    return (total as num).toDouble();
  }

  // Tutup database (panggil bila app nak keluar — optional).
  Future<void> close() async {
    final db = await database;
    db.close();
  }
}
