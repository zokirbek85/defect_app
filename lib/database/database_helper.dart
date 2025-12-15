import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import '../models/product.dart';
import '../models/defect_type.dart';
import '../models/product_defect.dart';
import 'web_storage.dart';

/// DatabaseHelper manages all local database operations
/// Uses sqflite for mobile and desktop platforms
/// Uses SharedPreferences (localStorage) for web platform
class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;
  static final WebStorage _webStorage = WebStorage.instance;

  DatabaseHelper._init();

  /// Get database instance, create if doesn't exist
  Future<Database> get database async {
    print('🔵 DatabaseHelper: Getting database instance');
    if (_database != null) {
      print('🔵 DatabaseHelper: Returning existing database');
      return _database!;
    }
    print('🔵 DatabaseHelper: Initializing new database');
    _database = await _initDB('defect_analyzer.db');
    print('✅ DatabaseHelper: Database initialized successfully');
    return _database!;
  }

  /// Initialize database and create tables
  Future<Database> _initDB(String filePath) async {
    String path;

    print('🔵 DatabaseHelper: Determining platform...');
    // Get the correct database path based on platform
    if (kIsWeb) {
      // For web, use just the filename (IndexedDB doesn't need paths)
      print('🔵 DatabaseHelper: Platform is WEB, using IndexedDB');
      path = filePath;
    } else if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      // For desktop platforms, use application documents directory
      print('🔵 DatabaseHelper: Platform is DESKTOP');
      final appDocDir = await getApplicationDocumentsDirectory();
      path = join(appDocDir.path, filePath);
    } else {
      // For mobile platforms, use getDatabasesPath()
      print('🔵 DatabaseHelper: Platform is MOBILE');
      final dbPath = await getDatabasesPath();
      path = join(dbPath, filePath);
    }

    print('🔵 DatabaseHelper: Database path: $path');
    print('🔵 DatabaseHelper: Opening database...');
    final db = await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
    print('✅ DatabaseHelper: Database opened successfully');
    return db;
  }

  /// Create database tables
  Future _createDB(Database db, int version) async {
    // Products table
    await db.execute('''
      CREATE TABLE products (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        brand TEXT NOT NULL,
        category TEXT NOT NULL,
        productName TEXT NOT NULL,
        size TEXT NOT NULL,
        totalDefectQty INTEGER NOT NULL,
        fixableQty INTEGER DEFAULT 0,
        nonFixableQty INTEGER DEFAULT 0
      )
    ''');

    // DefectTypes table
    await db.execute('''
      CREATE TABLE defectTypes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE,
        isDefault INTEGER DEFAULT 0
      )
    ''');

    // ProductDefects table
    await db.execute('''
      CREATE TABLE productDefects (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        productId INTEGER NOT NULL,
        defectTypeId INTEGER NOT NULL,
        qty INTEGER NOT NULL,
        FOREIGN KEY (productId) REFERENCES products (id) ON DELETE CASCADE,
        FOREIGN KEY (defectTypeId) REFERENCES defectTypes (id) ON DELETE CASCADE
      )
    ''');

    // Create indexes for better query performance
    await db.execute(
      'CREATE INDEX idx_product_defects_product ON productDefects(productId)',
    );
    await db.execute(
      'CREATE INDEX idx_product_defects_type ON productDefects(defectTypeId)',
    );

    // Preload default defect types
    await _preloadDefectTypes(db);
  }

  /// Preload default defect types (Uzbek warehouse terminology)
  Future _preloadDefectTypes(Database db) async {
    final defaultDefects = [
      'doshechka',
      "burchak ko'chgan",
      "qoplama ko'chgan",
      'yon stoevoy',
      'kabel singan',
      'panel buzilgan',
      'tutqich yo\'q',
      'chizilgan',
      'yorilib ketgan',
      'ranglar mos emas',
    ];

    for (final defectName in defaultDefects) {
      await db.insert('defectTypes', {'name': defectName, 'isDefault': 1});
    }
  }

  // ==================== PRODUCT OPERATIONS ====================

  /// Insert a new product
  Future<int> insertProduct(Product product) async {
    // Web platform: use insertProducts instead
    if (kIsWeb) {
      await _webStorage.insertProducts([product]);
      return product.id ?? 0;
    }

    final db = await database;
    return await db.insert('products', product.toMap());
  }

  /// Insert multiple products in a batch (optimized for bulk import)
  Future<void> insertProducts(List<Product> products) async {
    print('🔵 DatabaseHelper: insertProducts called with ${products.length} products');

    // Use web storage for web platform
    if (kIsWeb) {
      await _webStorage.insertProducts(products);
      return;
    }

    final db = await database;
    print('🔵 DatabaseHelper: Creating batch...');
    final batch = db.batch();

    for (final product in products) {
      batch.insert('products', product.toMap());
    }

    print('🔵 DatabaseHelper: Committing batch...');
    await batch.commit(noResult: true);
    print('✅ DatabaseHelper: Batch committed successfully');
  }

  /// Get all products
  Future<List<Product>> getAllProducts() async {
    // Use web storage for web platform
    if (kIsWeb) {
      return await _webStorage.getAllProducts();
    }

    final db = await database;
    final result = await db.query('products', orderBy: 'brand, productName');
    return result.map((map) => Product.fromMap(map)).toList();
  }

  /// Get a single product by ID
  Future<Product?> getProduct(int id) async {
    // Web platform
    if (kIsWeb) {
      return await _webStorage.getProduct(id);
    }

    final db = await database;
    final result = await db.query('products', where: 'id = ?', whereArgs: [id]);

    if (result.isEmpty) return null;
    return Product.fromMap(result.first);
  }

  /// Update a product
  Future<int> updateProduct(Product product) async {
    // Web platform: not implemented yet (reload products list instead)
    if (kIsWeb) {
      return 0;
    }

    final db = await database;
    return await db.update(
      'products',
      product.toMap(),
      where: 'id = ?',
      whereArgs: [product.id],
    );
  }

  /// Delete a product (cascade deletes associated defects)
  Future<int> deleteProduct(int id) async {
    // Web platform: not implemented yet
    if (kIsWeb) {
      return 0;
    }

    final db = await database;
    return await db.delete('products', where: 'id = ?', whereArgs: [id]);
  }

  /// Delete all products (for clearing data before new import)
  Future<void> deleteAllProducts() async {
    print('🔵 DatabaseHelper: deleteAllProducts called');

    // Use web storage for web platform
    if (kIsWeb) {
      await _webStorage.deleteAllProducts();
      return;
    }

    final db = await database;
    print('🔵 DatabaseHelper: Deleting product defects...');
    await db.delete('productDefects');
    print('🔵 DatabaseHelper: Deleting products...');
    await db.delete('products');
    print('✅ DatabaseHelper: All products deleted');
  }

  /// Search products by text (searches in brand, category, productName, size)
  Future<List<Product>> searchProducts(String query) async {
    // Use web storage for web platform
    if (kIsWeb) {
      return await _webStorage.searchProducts(query);
    }

    final db = await database;
    final result = await db.query(
      'products',
      where:
          'brand LIKE ? OR category LIKE ? OR productName LIKE ? OR size LIKE ?',
      whereArgs: ['%$query%', '%$query%', '%$query%', '%$query%'],
      orderBy: 'brand, productName',
    );
    return result.map((map) => Product.fromMap(map)).toList();
  }

  // ==================== DEFECT TYPE OPERATIONS ====================

  /// Insert a new defect type
  Future<int> insertDefectType(DefectType defectType) async {
    // Web platform: use getOrCreateDefectType instead
    if (kIsWeb) {
      await _webStorage.getOrCreateDefectType(defectType.name);
      return defectType.id ?? 0;
    }

    final db = await database;
    return await db.insert('defectTypes', defectType.toMap());
  }

  /// Get all defect types
  Future<List<DefectType>> getAllDefectTypes() async {
    // Use web storage for web platform
    if (kIsWeb) {
      return await _webStorage.getAllDefectTypes();
    }

    final db = await database;
    final result = await db.query(
      'defectTypes',
      orderBy: 'isDefault DESC, name',
    );
    return result.map((map) => DefectType.fromMap(map)).toList();
  }

  /// Get defect type by ID
  Future<DefectType?> getDefectType(int id) async {
    // Web platform: get from list
    if (kIsWeb) {
      final defectTypes = await _webStorage.getAllDefectTypes();
      try {
        return defectTypes.firstWhere((dt) => dt.id == id);
      } catch (e) {
        return null;
      }
    }

    final db = await database;
    final result = await db.query(
      'defectTypes',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (result.isEmpty) return null;
    return DefectType.fromMap(result.first);
  }

  /// Get or create defect type by name (returns existing or creates new)
  Future<DefectType> getOrCreateDefectType(String name) async {
    // Use web storage for web platform
    if (kIsWeb) {
      return await _webStorage.getOrCreateDefectType(name);
    }

    final db = await database;
    final result = await db.query(
      'defectTypes',
      where: 'name = ?',
      whereArgs: [name],
    );

    if (result.isNotEmpty) {
      return DefectType.fromMap(result.first);
    }

    // Create new custom defect type
    final id = await db.insert('defectTypes', {'name': name, 'isDefault': 0});

    return DefectType(id: id, name: name, isDefault: false);
  }

  // ==================== PRODUCT DEFECT OPERATIONS ====================

  /// Insert a new product defect
  Future<int> insertProductDefect(ProductDefect defect) async {
    // Web platform: defects not supported yet
    if (kIsWeb) {
      print('⚠️ Product defects not supported on web platform yet');
      return 0;
    }

    final db = await database;
    return await db.insert('productDefects', defect.toMap());
  }

  /// Get all defects for a specific product (with defect type names)
  Future<List<ProductDefect>> getProductDefects(int productId) async {
    // Web platform: defects not supported yet
    if (kIsWeb) {
      return [];
    }

    final db = await database;
    final result = await db.rawQuery(
      '''
      SELECT pd.*, dt.name as defectTypeName
      FROM productDefects pd
      JOIN defectTypes dt ON pd.defectTypeId = dt.id
      WHERE pd.productId = ?
      ORDER BY pd.id
    ''',
      [productId],
    );

    return result.map((map) => ProductDefect.fromMap(map)).toList();
  }

  /// Update a product defect
  Future<int> updateProductDefect(ProductDefect defect) async {
    // Web platform: defects not supported yet
    if (kIsWeb) {
      return 0;
    }

    final db = await database;
    return await db.update(
      'productDefects',
      defect.toMap(),
      where: 'id = ?',
      whereArgs: [defect.id],
    );
  }

  /// Delete a product defect
  Future<int> deleteProductDefect(int id) async {
    // Web platform: defects not supported yet
    if (kIsWeb) {
      return 0;
    }

    final db = await database;
    return await db.delete('productDefects', where: 'id = ?', whereArgs: [id]);
  }

  /// Get sum of all defect quantities for a product
  Future<int> getProductDefectSum(int productId) async {
    // Web platform: defects not supported yet
    if (kIsWeb) {
      return 0;
    }

    final db = await database;
    final result = await db.rawQuery(
      '''
      SELECT COALESCE(SUM(qty), 0) as total
      FROM productDefects
      WHERE productId = ?
    ''',
      [productId],
    );

    return result.first['total'] as int;
  }

  // ==================== UTILITY OPERATIONS ====================

  /// Close database connection
  Future close() async {
    if (kIsWeb) {
      return;
    }
    final db = await database;
    db.close();
  }

  /// Reset database (delete all data except default defect types)
  Future<void> resetDatabase() async {
    if (kIsWeb) {
      await _webStorage.resetStorage();
      return;
    }

    final db = await database;
    await db.delete('productDefects');
    await db.delete('products');
    await db.delete('defectTypes', where: 'isDefault = 0');
  }
}
