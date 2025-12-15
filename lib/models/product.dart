/// Product model representing a grouped product with defect information
class Product {
  final int? id;
  final String brand;
  final String category;
  final String productName;
  final String size;
  final int totalDefectQty;
  int fixableQty;
  int nonFixableQty;

  Product({
    this.id,
    required this.brand,
    required this.category,
    required this.productName,
    required this.size,
    required this.totalDefectQty,
    this.fixableQty = 0,
    this.nonFixableQty = 0,
  });

  /// Convert Product to Map for database storage
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'brand': brand,
      'category': category,
      'productName': productName,
      'size': size,
      'totalDefectQty': totalDefectQty,
      'fixableQty': fixableQty,
      'nonFixableQty': nonFixableQty,
    };
  }

  /// Create Product from Map (database row)
  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'] as int?,
      brand: (map['brand'] as String?) ?? '',
      category: (map['category'] as String?) ?? '',
      productName: (map['productName'] as String?) ?? '',
      size: (map['size'] as String?) ?? '',
      totalDefectQty: (map['totalDefectQty'] as int?) ?? 0,
      fixableQty: (map['fixableQty'] as int?) ?? 0,
      nonFixableQty: (map['nonFixableQty'] as int?) ?? 0,
    );
  }

  /// Get a display name for the product
  String get displayName => '$brand - $productName ($size)';

  /// Copy product with updated values
  Product copyWith({
    int? id,
    String? brand,
    String? category,
    String? productName,
    String? size,
    int? totalDefectQty,
    int? fixableQty,
    int? nonFixableQty,
  }) {
    return Product(
      id: id ?? this.id,
      brand: brand ?? this.brand,
      category: category ?? this.category,
      productName: productName ?? this.productName,
      size: size ?? this.size,
      totalDefectQty: totalDefectQty ?? this.totalDefectQty,
      fixableQty: fixableQty ?? this.fixableQty,
      nonFixableQty: nonFixableQty ?? this.nonFixableQty,
    );
  }
}
