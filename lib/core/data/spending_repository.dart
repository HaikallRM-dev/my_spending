import 'package:hive_flutter/hive_flutter.dart';

import '../models/group.dart';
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

  Future<List<Group>> getGroups();
  Future<void> addGroup(Group g);
  Future<void> updateGroup(Group g);
  Future<void> deleteGroup(String id);
}

/// Implementasi LOCAL guna Hive. Prototaip guna ini.
/// Tiada codegen: simpan sebagai Map biasa.
class HiveSpendingRepository implements SpendingRepository {
  static const String _txBox = 'transactions';
  static const String _groupBox = 'groups';
  late Box<dynamic> _tx;
  late Box<dynamic> _groups;

  @override
  Future<void> init() async {
    await Hive.initFlutter();
    _tx = await Hive.openBox(_txBox);
    _groups = await Hive.openBox(_groupBox);
  }

  @override
  Future<List<Transaction>> getAll() async {
    final list = _tx.values
        .whereType<Map>()
        .map((m) => Transaction.fromMap(Map<String, dynamic>.from(m)))
        .toList();
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  @override
  Future<void> add(Transaction tx) async => _tx.put(tx.id, tx.toMap());

  @override
  Future<void> update(Transaction tx) async => _tx.put(tx.id, tx.toMap());

  @override
  Future<void> delete(String id) async => _tx.delete(id);

  /// Padam kumpulan + semua transaksi miliknya (cascade).
  @override
  Future<void> deleteGroup(String id) async {
    final keys = _tx.values
        .whereType<Map>()
        .where((m) => (m['groupId'] as String?) == id)
        .map((m) => m['id'] as String)
        .toList();
    for (final k in keys) {
      await _tx.delete(k);
    }
    await _groups.delete(id);
  }

  @override
  Future<List<Group>> getGroups() async {
    final list = _groups.values
        .whereType<Map>()
        .map((m) => Group.fromMap(Map<String, dynamic>.from(m)))
        .toList();
    list.sort((a, b) => a.name.compareTo(b.name));
    return list;
  }

  @override
  Future<void> addGroup(Group g) async => _groups.put(g.id, g.toMap());

  @override
  Future<void> updateGroup(Group g) async => _groups.put(g.id, g.toMap());
}
