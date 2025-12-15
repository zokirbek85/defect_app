/// DefectType model representing a type of defect
/// Can be default (preloaded) or custom (user-created)
class DefectType {
  final int? id;
  final String name;
  final bool isDefault;

  DefectType({this.id, required this.name, this.isDefault = false});

  /// Convert DefectType to Map for database storage
  Map<String, dynamic> toMap() {
    return {'id': id, 'name': name, 'isDefault': isDefault ? 1 : 0};
  }

  /// Create DefectType from Map (database row)
  factory DefectType.fromMap(Map<String, dynamic> map) {
    return DefectType(
      id: map['id'] as int?,
      name: map['name'] as String,
      isDefault: (map['isDefault'] as int) == 1,
    );
  }

  /// Copy defect type with updated values
  DefectType copyWith({int? id, String? name, bool? isDefault}) {
    return DefectType(
      id: id ?? this.id,
      name: name ?? this.name,
      isDefault: isDefault ?? this.isDefault,
    );
  }
}
