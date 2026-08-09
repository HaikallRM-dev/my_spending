// File path: lib/models/group.dart
//
// Model untuk satu "kumpulan" (group) belanja.
// Model = struktur data. Dia cakap "apa yang ada dalam satu group".
// Kita guna class biasa dengan method toMap / fromMap supaya senang
// simpan ke SQLite dan baca balik.

class Group {
  final int? id; // id auto-generate oleh SQLite (null bila baru dicipta)
  final String title;
  final String currency;
  final String role;
  final String category; // Travel, Food, Bills, Shopping, Others
  final String type; // 'personal' atau 'multiple'
  final int archived; // 0 = aktif, 1 = diarkib
  final int colorValue; // simpan warna sebagai integer (0xFFD4EDBC)

  Group({
    this.id,
    required this.title,
    this.currency = 'MYR',
    this.role = 'Owner',
    required this.category,
    this.type = 'personal',
    this.archived = 0,
    this.colorValue = 0xFFD4EDBC, // default: light lime green
  });

  // Tukar object -> Map (untuk INSERT ke SQLite)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'currency': currency,
      'role': role,
      'category': category,
      'type': type,
      'archived': archived,
      'colorValue': colorValue,
    };
  }

  // Tukar Map (dari SQLite) -> object Group
  factory Group.fromMap(Map<String, dynamic> map) {
    return Group(
      id: map['id'],
      title: map['title'],
      currency: map['currency'],
      role: map['role'],
      category: map['category'],
      type: map['type'],
      archived: map['archived'],
      colorValue: map['colorValue'],
    );
  }
}
