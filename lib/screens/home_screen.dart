import 'package:flutter/material.dart';
import '../services/excel_import_service.dart';
import '../services/excel_export_service.dart';
import '../database/database_helper.dart';
import 'product_list_screen.dart';

/// Home screen with import and export functionality
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ExcelImportService _importService = ExcelImportService();
  final ExcelExportService _exportService = ExcelExportService();
  final DatabaseHelper _db = DatabaseHelper.instance;

  bool _isLoading = false;
  String? _statusMessage;
  int _productCount = 0;

  @override
  void initState() {
    super.initState();
    _loadProductCount();
  }

  /// Load current product count from database
  Future<void> _loadProductCount() async {
    try {
      final products = await _db.getAllProducts();
      setState(() {
        _productCount = products.length;
      });
    } catch (e) {
      // Error loading product count - silently fail
    }
  }

  /// Import Excel file
  Future<void> _importExcel() async {
    setState(() {
      _isLoading = true;
      _statusMessage = null;
    });

    try {
      // Pick file and get bytes
      final bytes = await _importService.pickExcelFile();

      if (bytes == null) {
        setState(() {
          _isLoading = false;
          _statusMessage = 'No file selected';
        });
        return;
      }

      // Import file from bytes
      final count = await _importService.importExcelFile(bytes);

      setState(() {
        _isLoading = false;
        _productCount = count;
        _statusMessage = 'Successfully imported $count products';
      });

      // Show success dialog
      if (mounted) {
        _showSuccessDialog(count);
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _statusMessage = 'Import failed: ${e.toString()}';
      });

      // Show error dialog
      if (mounted) {
        _showErrorDialog('Import Failed', e.toString());
      }
    }
  }

  /// Export to Excel
  Future<void> _exportExcel() async {
    if (_productCount == 0) {
      _showErrorDialog('No Data', 'Please import data first before exporting.');
      return;
    }

    setState(() {
      _isLoading = true;
      _statusMessage = null;
    });

    try {
      final filePath = await _exportService.exportToExcel();

      setState(() {
        _isLoading = false;
        _statusMessage = 'Export successful';
      });

      // Show success dialog with share option
      if (mounted) {
        _showExportSuccessDialog(filePath);
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _statusMessage = 'Export failed: ${e.toString()}';
      });

      if (mounted) {
        _showErrorDialog('Export Failed', e.toString());
      }
    }
  }

  /// Navigate to product list
  void _viewProducts() {
    if (_productCount == 0) {
      _showErrorDialog('No Data', 'Please import data first.');
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ProductListScreen()),
    ).then((_) => _loadProductCount()); // Reload count when returning
  }

  /// Clear all data
  Future<void> _clearData() async {
    final confirmed = await _showConfirmDialog(
      'Clear All Data',
      'Are you sure you want to delete all products and defect data? This cannot be undone.',
    );

    if (confirmed != true) return;

    setState(() {
      _isLoading = true;
    });

    try {
      await _db.resetDatabase();

      setState(() {
        _isLoading = false;
        _productCount = 0;
        _statusMessage = 'All data cleared';
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _statusMessage = 'Failed to clear data: ${e.toString()}';
      });
    }
  }

  /// Show success dialog after import
  void _showSuccessDialog(int count) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Import Successful'),
        content: Text(
          'Successfully imported $count products.\n\nYou can now view and analyze the defects.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _viewProducts();
            },
            child: const Text('VIEW PRODUCTS'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  /// Show export success dialog with share option
  void _showExportSuccessDialog(String filePath) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Export Successful'),
        content: Text('File saved to:\n$filePath'),
        actions: [
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                await _exportService.shareExcelFile(filePath);
              } catch (e) {
                _showErrorDialog('Share Failed', e.toString());
              }
            },
            child: const Text('SHARE'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  /// Show error dialog
  void _showErrorDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  /// Show confirmation dialog
  Future<bool?> _showConfirmDialog(String title, String message) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('CANCEL'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('DELETE'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Defect Analyzer'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // App title and icon
              const Icon(Icons.assessment, size: 80, color: Colors.blue),
              const SizedBox(height: 16),
              const Text(
                'Warehouse Defect Analyzer',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Analyze and report product defects',
                style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 48),

              // Product count card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      const Text(
                        'Products in Database',
                        style: TextStyle(fontSize: 16),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '$_productCount',
                        style: const TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Status message
              if (_statusMessage != null)
                Container(
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: _statusMessage!.contains('failed') ||
                            _statusMessage!.contains('error')
                        ? Colors.red[100]
                        : Colors.green[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _statusMessage!,
                    style: TextStyle(
                      fontSize: 14,
                      color: _statusMessage!.contains('failed') ||
                              _statusMessage!.contains('error')
                          ? Colors.red[900]
                          : Colors.green[900],
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),

              // Loading indicator
              if (_isLoading) const Center(child: CircularProgressIndicator()),

              if (!_isLoading) ...[
                // Import Excel button
                ElevatedButton.icon(
                  onPressed: _importExcel,
                  icon: const Icon(Icons.upload_file, size: 28),
                  label: const Text(
                    'IMPORT EXCEL',
                    style: TextStyle(fontSize: 18),
                  ),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                  ),
                ),
                const SizedBox(height: 16),

                // View Products button
                ElevatedButton.icon(
                  onPressed: _viewProducts,
                  icon: const Icon(Icons.list, size: 28),
                  label: const Text(
                    'VIEW PRODUCTS',
                    style: TextStyle(fontSize: 18),
                  ),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                ),
                const SizedBox(height: 16),

                // Export Excel button
                ElevatedButton.icon(
                  onPressed: _exportExcel,
                  icon: const Icon(Icons.download, size: 28),
                  label: const Text(
                    'EXPORT TO EXCEL',
                    style: TextStyle(fontSize: 18),
                  ),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                  ),
                ),
                const SizedBox(height: 32),

                // Clear data button (secondary)
                OutlinedButton.icon(
                  onPressed: _clearData,
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('CLEAR ALL DATA'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    foregroundColor: Colors.red,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
