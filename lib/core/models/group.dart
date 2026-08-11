import 'package:uuid/uuid.dart';

/// Satu kumpulan (rumah, rakan sebilik, keluarga, projek).
/// Di dalam kumpulan boleh masukkan bil (bill) dan perbelanjaan (expense).
class Group {
  Group({
    String? id,
    required this.name,
    this.description,
    this.memberCount = 1,
    this.colorHex,
  }) : id = id ?? const Uuid().v4();

  final String id;
  final String name;
  final String? description;
  final int memberCount;
  final String? colorHex;

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'description': description,
        'memberCount': memberCount,
        'colorHex': colorHex,
      };

  factory Group.fromMap(Map<dynamic, dynamic> map) => Group(
        id: map['id'] as String,
        name: map['name'] as String,
        description: map['description'] as String?,
        memberCount: (map['memberCount'] as num?)?.toInt() ?? 1,
        colorHex: map['colorHex'] as String?,
      );
}
