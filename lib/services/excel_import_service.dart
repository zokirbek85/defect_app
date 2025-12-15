import 'dart:typed_data';
import 'package:excel/excel.dart';
import 'package:file_picker/file_picker.dart';
import '../models/product.dart';
import '../database/database_helper.dart';

/// ExcelImportService handles importing Excel files and parsing product data
class ExcelImportService {
  final DatabaseHelper _db = DatabaseHelper.instance;

  /// Pick an Excel file and return bytes
  /// Works on both web and mobile platforms
  Future<Uint8List?> pickExcelFile() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['xlsx', 'xls'],
        withData: true, // Important for web - loads file as bytes
      );

      if (result != null && result.files.single.bytes != null) {
        return result.files.single.bytes!;
      }
      return null;
    } catch (e) {
      throw Exception('Failed to pick file: $e');
    }
  }

  /// Import Excel file from bytes and save products to database
  /// Returns the number of products imported
  Future<int> importExcelFile(Uint8List bytes) async {
    try {
      print('🔵 Starting Excel import, file size: ${bytes.length} bytes');

      // Decode Excel file from bytes
      print('🔵 Decoding Excel file...');
      final excel = Excel.decodeBytes(bytes);
      print('🔵 Excel decoded successfully');

      // Get first sheet
      if (excel.tables.isEmpty) {
        throw Exception('Excel file has no sheets');
      }

      final sheet = excel.tables[excel.tables.keys.first];
      if (sheet == null || sheet.rows.isEmpty) {
        throw Exception('Excel sheet is empty');
      }
      print('🔵 Found sheet with ${sheet.rows.length} rows');

      // Parse header row to find column indices
      final headerRow = sheet.rows.first;
      final columnIndices = _parseHeaderRow(headerRow);
      print('🔵 Header parsed: $columnIndices');

      // Validate required columns exist
      _validateColumns(columnIndices);
      print('🔵 Columns validated');

      // Parse data rows and group by product key
      final productsMap = <String, Product>{};

      for (int i = 1; i < sheet.rows.length; i++) {
        final row = sheet.rows[i];

        // Skip empty rows
        if (_isEmptyRow(row)) continue;

        try {
          final product = _parseRow(row, columnIndices);
          final key = _getProductKey(product);

          // Group products with same key
          if (productsMap.containsKey(key)) {
            // Sum the defect quantities
            final existing = productsMap[key]!;
            productsMap[key] = existing.copyWith(
              totalDefectQty: existing.totalDefectQty + product.totalDefectQty,
            );
          } else {
            productsMap[key] = product;
          }
        } catch (e) {
          // Skip error rows and continue processing
          print('⚠️ Error parsing row ${i + 1}: $e');
        }
      }
      print('🔵 Parsed ${productsMap.length} unique products');

      // Delete existing data before importing new data
      print('🔵 Deleting existing products...');
      await _db.deleteAllProducts();
      print('🔵 Existing products deleted');

      // Insert all products into database
      final products = productsMap.values.toList();
      print('🔵 Inserting ${products.length} products into database...');
      await _db.insertProducts(products);
      print('✅ Import completed successfully: ${products.length} products');

      return products.length;
    } catch (e) {
      print('❌ Import failed: $e');
      throw Exception('Failed to import Excel file: $e');
    }
  }

  /// Parse header row to find column indices
  Map<String, int> _parseHeaderRow(List<Data?> headerRow) {
    final indices = <String, int>{};

    for (int i = 0; i < headerRow.length; i++) {
      final cellValue = headerRow[i]?.value?.toString().toLowerCase().trim();
      if (cellValue == null) continue;

      // Map various possible column names to standard keys
      if (cellValue.contains('brand') || cellValue.contains('брэнд')) {
        indices['brand'] = i;
      } else if (cellValue.contains('category') ||
          cellValue.contains('категория')) {
        indices['category'] = i;
      } else if (cellValue.contains('product') && cellValue.contains('name') ||
          cellValue.contains('название') ||
          cellValue.contains('mahsulot')) {
        indices['product_name'] = i;
      } else if (cellValue.contains('size') ||
          cellValue.contains('o\'lcham') ||
          cellValue.contains('размер')) {
        indices['size'] = i;
      } else if (cellValue.contains('defect') && cellValue.contains('qty') ||
          cellValue.contains('nuqson') ||
          cellValue.contains('дефект')) {
        indices['defect_qty'] = i;
      }
    }

    return indices;
  }

  /// Validate that all required columns exist
  void _validateColumns(Map<String, int> indices) {
    final required = [
      'brand',
      'category',
      'product_name',
      'size',
      'defect_qty',
    ];
    final missing = <String>[];

    for (final col in required) {
      if (!indices.containsKey(col)) {
        missing.add(col);
      }
    }

    if (missing.isNotEmpty) {
      throw Exception(
        'Missing required columns: ${missing.join(", ")}\n'
        'Required columns: brand, category, product_name, size, defect_qty',
      );
    }
  }

  /// Parse a single row into a Product
  Product _parseRow(List<Data?> row, Map<String, int> indices) {
    final brand = _getCellValue(row, indices['brand']!);
    final category = _getCellValue(row, indices['category']!);
    final productName = _getCellValue(row, indices['product_name']!);
    final size = _getCellValue(row, indices['size']!);
    final defectQtyStr = _getCellValue(row, indices['defect_qty']!);

    // Parse defect quantity as integer
    int defectQty;
    try {
      defectQty = int.parse(defectQtyStr.replaceAll(RegExp(r'[^\d]'), ''));
    } catch (e) {
      throw Exception('Invalid defect quantity: $defectQtyStr');
    }

    return Product(
      brand: brand,
      category: category,
      productName: productName,
      size: size,
      totalDefectQty: defectQty,
    );
  }

  /// Get cell value as string
  String _getCellValue(List<Data?> row, int index) {
    if (index >= row.length || row[index] == null) {
      return '';
    }
    return row[index]!.value?.toString().trim() ?? '';
  }

  /// Check if row is empty
  bool _isEmptyRow(List<Data?> row) {
    for (final cell in row) {
      if (cell != null &&
          cell.value != null &&
          cell.value.toString().trim().isNotEmpty) {
        return false;
      }
    }
    return true;
  }

  /// Generate unique key for grouping products
  String _getProductKey(Product product) {
    return '${product.brand}|${product.category}|${product.productName}|${product.size}';
  }
}
