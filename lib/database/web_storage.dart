import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product.dart';
import '../models/defect_type.dart';

/// Web-specific storage using server-side JSON file
/// Data is stored at /var/www/erp.maxdoors.uz/assets/products.json
class WebStorage {
  static final WebStorage instance = WebStorage._init();
  static const String _apiUrl = '/api/products.php';

  WebStorage._init();

  // ==================== PRODUCT OPERATIONS ====================

  Future<void> insertProducts(List<Product> products) async {
    print('🔵 WebStorage: Saving ${products.length} products to server');

    try {
      final jsonList = products.map((p) => p.toMap()).toList();
      final response = await http.post(
        Uri.parse(_apiUrl),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(jsonList),
      );

      if (response.statusCode == 200) {
        print('✅ WebStorage: Products saved successfully to server');
      } else {
        print('❌ WebStorage: Failed to save - ${response.statusCode}');
        throw Exception('Failed to save products: ${response.body}');
      }
    } catch (e) {
      print('❌ WebStorage: Error saving products - $e');
      throw Exception('Failed to save products: $e');
    }
  }

  Future<List<Product>> getAllProducts() async {
    print('🔵 WebStorage: Loading products from server');

    try {
      final response = await http.get(Uri.parse(_apiUrl));

      if (response.statusCode == 200) {
        final jsonString = response.body;
        if (jsonString.isEmpty || jsonString == '[]') {
          print('🔵 WebStorage: No products found on server');
          return [];
        }

        final jsonList = json.decode(jsonString);
        if (jsonList is! List) {
          print('❌ WebStorage: Invalid response format');
          return [];
        }

        final products = jsonList
            .map((json) {
              if (json is Map<String, dynamic>) {
                return Product.fromMap(json);
              }
              return null;
            })
            .whereType<Product>()
            .toList();
        print('🔵 WebStorage: Loaded ${products.length} products from server');
        return products;
      } else {
        print('❌ WebStorage: Failed to load - ${response.statusCode}');
        return [];
      }
    } catch (e) {
      print('❌ WebStorage: Error loading products - $e');
      return [];
    }
  }

  Future<Product?> getProduct(int id) async {
    final products = await getAllProducts();
    try {
      return products.firstWhere((p) => p.id == id);
    } catch (e) {
      return null;
    }
  }

  Future<void> deleteAllProducts() async {
    print('🔵 WebStorage: Deleting all products from server');

    try {
      final response = await http.delete(Uri.parse(_apiUrl));

      if (response.statusCode == 200) {
        print('✅ WebStorage: All products deleted from server');
      } else {
        print('❌ WebStorage: Failed to delete - ${response.statusCode}');
      }
    } catch (e) {
      print('❌ WebStorage: Error deleting products - $e');
    }
  }

  Future<List<Product>> searchProducts(String query) async {
    final products = await getAllProducts();
    final lowerQuery = query.toLowerCase();

    return products.where((p) {
      return p.brand.toLowerCase().contains(lowerQuery) ||
          p.category.toLowerCase().contains(lowerQuery) ||
          p.productName.toLowerCase().contains(lowerQuery) ||
          p.size.toLowerCase().contains(lowerQuery);
    }).toList();
  }

  // ==================== DEFECT TYPE OPERATIONS ====================

  Future<List<DefectType>> getAllDefectTypes() async {
    // For now, just return default defect types
    // Can be extended to store on server if needed
    return _getDefaultDefectTypes();
  }

  Future<DefectType> getOrCreateDefectType(String name) async {
    final defectTypes = await getAllDefectTypes();

    try {
      return defectTypes.firstWhere((dt) => dt.name == name);
    } catch (e) {
      // Create new defect type
      final newDefectType = DefectType(
        id: defectTypes.length + 1,
        name: name,
        isDefault: false,
      );

      return newDefectType;
    }
  }

  List<DefectType> _getDefaultDefectTypes() {
    final defaultDefects = [
      'doshechka',
      "burchak ko'chgan",
      "qoplama ko'chgan",
      'yon stoevoy',
      'kabel singan',
      'panel buzilgan',
      "tutqich yo'q",
      'chizilgan',
      'yorilib ketgan',
      'ranglar mos emas',
    ];

    return defaultDefects
        .asMap()
        .entries
        .map((entry) => DefectType(
              id: entry.key + 1,
              name: entry.value,
              isDefault: true,
            ))
        .toList();
  }

  // ==================== UTILITY OPERATIONS ====================

  Future<void> resetStorage() async {
    print('🔵 WebStorage: Resetting server storage');
    await deleteAllProducts();
    print('✅ WebStorage: Server storage reset complete');
  }
}
