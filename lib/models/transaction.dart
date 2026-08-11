// File path: lib/models/transaction.dart
//
// Model untuk satu "transaksi" (perbelanjaan) dalam sebuah group.
// Setiap transaksi milik satu group (dikaitkan guna groupId).

class ExpenseTransaction {
  final int? id;
  final int groupId; // kunci asing: transaksi ni milik group mana
  final String title; // contoh: "Lunch", "Grab", "Grocery"
  final double amount; // jumlah duit (RM)
  final String category; // sama kategori macam group, atau bebas
  final int dateMillis; // tarikh sebagai epoch milliseconds

  ExpenseTransaction({
    this.id,
    required this.groupId,
    required this.title,
    required this.amount,
    required this.category,
    required this.dateMillis,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'groupId': groupId,
      'title': title,
      'amount': amount,
      'category': category,
      'dateMillis': dateMillis,
    };
  }

  factory ExpenseTransaction.fromMap(Map<String, dynamic> map) {
    return ExpenseTransaction(
      id: map['id'],
      groupId: map['groupId'],
      title: map['title'],
      amount: map['amount'],
      category: map['category'],
      dateMillis: map['dateMillis'],
    );
  }

  // Salinan dengan field diubah (untuk edit tanpa ubah asal).
  ExpenseTransaction copyWith({
    int? id,
    int? groupId,
    String? title,
    double? amount,
    String? category,
    int? dateMillis,
  }) {
    return ExpenseTransaction(
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      dateMillis: dateMillis ?? this.dateMillis,
    );
  }
}
