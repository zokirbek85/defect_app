import 'dart:io';
import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/product.dart';
import '../models/product_defect.dart';
import '../database/database_helper.dart';

/// ExcelExportService handles exporting product data to Excel files
class ExcelExportService {
  final DatabaseHelper _db = DatabaseHelper.instance;

  /// Export all products with their defects to an Excel file
  /// Returns the file path of the exported file
  Future<String> exportToExcel() async {
    try {
      // Create new Excel document
      final excel = Excel.createExcel();
      final sheet = excel['Defect Report'];

      // Remove default sheet if exists
      if (excel.tables.containsKey('Sheet1')) {
        excel.delete('Sheet1');
      }

      // Add header row with bold styling
      final headerStyle = CellStyle(
        bold: true,
      );

      final headers = [
        'brand',
        'category',
        'product_name',
        'size',
        'defect_qty',
        'defect_name',
        'qty',
        "tuzatib bo'ladi",
        "tuzatib bo'lmaydi",
      ];

      for (int i = 0; i < headers.length; i++) {
        final cell = sheet.cell(
          CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0),
        );
        cell.value = TextCellValue(headers[i]);
        cell.cellStyle = headerStyle;
      }

      // Get all products from database
      final products = await _db.getAllProducts();

      int currentRow = 1;

      // Process each product
      for (final product in products) {
        // Get all defects for this product
        final defects = await _db.getProductDefects(product.id!);

        if (defects.isEmpty) {
          // If no defects, just show product info with empty defect columns
          _writeProductRow(sheet, currentRow, product, null, isFirstRow: true);
          currentRow++;
        } else {
          // Write first defect row with full product info
          _writeProductRow(
            sheet,
            currentRow,
            product,
            defects.first,
            isFirstRow: true,
          );
          currentRow++;

          // Write subsequent defects (product info columns empty)
          for (int i = 1; i < defects.length; i++) {
            _writeProductRow(
              sheet,
              currentRow,
              product,
              defects[i],
              isFirstRow: false,
            );
            currentRow++;
          }
        }
      }

      // Auto-fit columns (approximate)
      _autoFitColumns(sheet, headers.length);

      // Save file to Downloads directory
      final filePath = await _saveExcelFile(excel);

      return filePath;
    } catch (e) {
      throw Exception('Failed to export Excel: $e');
    }
  }

  /// Write a product row to the Excel sheet
  void _writeProductRow(
    Sheet sheet,
    int rowIndex,
    Product product,
    ProductDefect? defect, {
    required bool isFirstRow,
  }) {
    int colIndex = 0;

    // Brand, Category, Product Name, Size - only on first row
    if (isFirstRow) {
      sheet
          .cell(
            CellIndex.indexByColumnRow(
              columnIndex: colIndex++,
              rowIndex: rowIndex,
            ),
          )
          .value = TextCellValue(
        product.brand,
      );
      sheet
          .cell(
            CellIndex.indexByColumnRow(
              columnIndex: colIndex++,
              rowIndex: rowIndex,
            ),
          )
          .value = TextCellValue(
        product.category,
      );
      sheet
          .cell(
            CellIndex.indexByColumnRow(
              columnIndex: colIndex++,
              rowIndex: rowIndex,
            ),
          )
          .value = TextCellValue(
        product.productName,
      );
      sheet
          .cell(
            CellIndex.indexByColumnRow(
              columnIndex: colIndex++,
              rowIndex: rowIndex,
            ),
          )
          .value = TextCellValue(
        product.size,
      );

      // Total defect qty - only on first row
      sheet
          .cell(
            CellIndex.indexByColumnRow(
              columnIndex: colIndex++,
              rowIndex: rowIndex,
            ),
          )
          .value = IntCellValue(
        product.totalDefectQty,
      );
    } else {
      // Skip first 5 columns for subsequent rows
      colIndex = 5;
    }

    // Defect name and qty
    if (defect != null) {
      sheet
          .cell(
            CellIndex.indexByColumnRow(
              columnIndex: colIndex++,
              rowIndex: rowIndex,
            ),
          )
          .value = TextCellValue(
        defect.defectTypeName ?? '',
      );
      sheet
          .cell(
            CellIndex.indexByColumnRow(
              columnIndex: colIndex++,
              rowIndex: rowIndex,
            ),
          )
          .value = IntCellValue(
        defect.qty,
      );
    } else {
      colIndex += 2; // Skip defect columns
    }

    // Fixable and Non-fixable - only on first row
    if (isFirstRow) {
      sheet
          .cell(
            CellIndex.indexByColumnRow(
              columnIndex: colIndex++,
              rowIndex: rowIndex,
            ),
          )
          .value = IntCellValue(
        product.fixableQty,
      );
      sheet
          .cell(
            CellIndex.indexByColumnRow(
              columnIndex: colIndex++,
              rowIndex: rowIndex,
            ),
          )
          .value = IntCellValue(
        product.nonFixableQty,
      );
    }
  }

  /// Auto-fit column widths (approximate)
  void _autoFitColumns(Sheet sheet, int columnCount) {
    for (int i = 0; i < columnCount; i++) {
      sheet.setColumnWidth(i, 20.0);
    }
  }

  /// Save Excel file to Downloads directory
  Future<String> _saveExcelFile(Excel excel) async {
    try {
      // Get Downloads directory
      Directory? directory;

      if (Platform.isAndroid) {
        // For Android, use external storage Downloads folder
        directory = Directory('/storage/emulated/0/Download');

        // Fallback to app's external directory if Downloads not accessible
        if (!await directory.exists()) {
          directory = await getExternalStorageDirectory();
        }
      } else {
        // For other platforms, use app documents directory
        directory = await getApplicationDocumentsDirectory();
      }

      if (directory == null) {
        throw Exception('Could not access storage directory');
      }

      // Create unique filename with timestamp
      final timestamp = DateTime.now()
          .toIso8601String()
          .replaceAll(':', '-')
          .split('.')
          .first;
      final fileName = 'defect_report_$timestamp.xlsx';
      final filePath = '${directory.path}/$fileName';

      // Encode and save file
      final fileBytes = excel.encode();
      if (fileBytes == null) {
        throw Exception('Failed to encode Excel file');
      }

      final file = File(filePath);
      await file.writeAsBytes(fileBytes);

      return filePath;
    } catch (e) {
      throw Exception('Failed to save Excel file: $e');
    }
  }

  /// Share the exported Excel file
  Future<void> shareExcelFile(String filePath) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) {
        throw Exception('File not found: $filePath');
      }

      await Share.shareXFiles(
        [XFile(filePath)],
        subject: 'Defect Analysis Report',
        text: 'Warehouse defect analysis report',
      );
    } catch (e) {
      throw Exception('Failed to share file: $e');
    }
  }
}
