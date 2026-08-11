import 'package:uuid/uuid.dart';

/// Jenis transaksi.
enum TxType { income, expense }

/// Kategori lalai. Boleh dikembangkan kemudian (database-backed categories).
const Map<TxType, List<String>> kDefaultCategories = {
  TxType.expense: [
    'Makan',
    'Pengangkutan',
    'Rumah',
    'Utiliti',
    'Hiburan',
    'Kesihatan',
    'Pendidikan',
    'Lain-lain',
  ],
  TxType.income: [
    'Gaji',
    'Bonus',
    'Side income',
    'Lain-lain',
  ],
};

/// Model satu transaksi kewangan.
/// Simpan sebagai Map ke dalam Hive (no codegen) supaya senang ditukar ke
/// sumber data lain (Firestore / Supabase / API) tanpa ubah UI.
class Transaction {
  Transaction({
    String? id,
    required this.type,
    required this.amount,
    required this.category,
    required this.date,
    this.note,
    this.groupId,
    this.isBill = false,
  }) : id = id ?? const Uuid().v4();

  final String id;
  final TxType type;
  final double amount;
  final String category;
  final DateTime date;
  final String? note;
  /// Null = peribadi (personal). Lain = milik kumpulan tertentu.
  final String? groupId;
  /// True = ini bil kumpulan (cth bil utiliti yang kena kutip ramai).
  final bool isBill;

  Map<String, dynamic> toMap() => {
        'id': id,
        'type': type.name,
        'amount': amount,
        'category': category,
        'date': date.toIso8601String(),
        'note': note,
        'groupId': groupId,
        'isBill': isBill,
      };

  factory Transaction.fromMap(Map<dynamic, dynamic> map) => Transaction(
        id: map['id'] as String,
        type: TxType.values.firstWhere((e) => e.name == map['type']),
        amount: (map['amount'] as num).toDouble(),
        category: map['category'] as String,
        date: DateTime.parse(map['date'] as String),
        note: map['note'] as String?,
        groupId: map['groupId'] as String?,
        isBill: map['isBill'] as bool? ?? false,
      );
}
