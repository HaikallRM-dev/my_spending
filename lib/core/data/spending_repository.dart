import 'package:hive_flutter/hive_flutter.dart';

import '../models/transaction.dart';

/// Abstrak repository. UI guna interface ini, bukan implementasi konkrit.
/// Bila nak sambung cloud/sync nanti, buat kelas baru (cth SpendingApiRepository)
/// yang implement interface sama — UI tak perlu diubah.
abstract class SpendingRepository {
  Future<void> init();
  Future<List<Transaction>> getAll();
  Future<void> add(Transaction tx);
  Future<void> update(Transaction tx);
  Future<void> delete(String id);
}

/// Implementasi LOCAL guna Hive. Prototaip guna ini.
/// Tiada codegen: simpan sebagai Map biasa.
class HiveSpendingRepository implements SpendingRepository {
  static const String _boxName = 'transactions';
  late Box<dynamic> _box;

  @override
  Future<void> init() async {
    await Hive.initFlutter();
    _box = await Hive.openBox(_boxName);
  }

  @override
  Future<List<Transaction>> getAll() async {
    final list = _box.values
        .whereType<Map>()
        .map((m) => Transaction.fromMap(Map<String, dynamic>.from(m)))
        .toList();
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  @override
  Future<void> add(Transaction tx) async {
    await _box.put(tx.id, tx.toMap());
  }

  @override
  Future<void> update(Transaction tx) async {
    await _box.put(tx.id, tx.toMap());
  }

  @override
  Future<void> delete(String id) async {
    await _box.delete(id);
  }
}
