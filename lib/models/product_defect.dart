/// ProductDefect model representing a specific defect instance for a product
class ProductDefect {
  final int? id;
  final int productId;
  final int defectTypeId;
  int qty;

  // Additional fields for UI display (not stored in DB)
  String? defectTypeName;

  ProductDefect({
    this.id,
    required this.productId,
    required this.defectTypeId,
    required this.qty,
    this.defectTypeName,
  });

  /// Convert ProductDefect to Map for database storage
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'productId': productId,
      'defectTypeId': defectTypeId,
      'qty': qty,
    };
  }

  /// Create ProductDefect from Map (database row)
  factory ProductDefect.fromMap(Map<String, dynamic> map) {
    return ProductDefect(
      id: map['id'] as int?,
      productId: map['productId'] as int,
      defectTypeId: map['defectTypeId'] as int,
      qty: map['qty'] as int,
      defectTypeName: map['defectTypeName'] as String?,
    );
  }

  /// Copy product defect with updated values
  ProductDefect copyWith({
    int? id,
    int? productId,
    int? defectTypeId,
    int? qty,
    String? defectTypeName,
  }) {
    return ProductDefect(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      defectTypeId: defectTypeId ?? this.defectTypeId,
      qty: qty ?? this.qty,
      defectTypeName: defectTypeName ?? this.defectTypeName,
    );
  }
}
