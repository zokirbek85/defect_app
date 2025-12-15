import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/product.dart';
import '../models/defect_type.dart';
import '../models/product_defect.dart';
import '../database/database_helper.dart';

/// Product detail screen for managing defects
class ProductDetailScreen extends StatefulWidget {
  final Product product;

  const ProductDetailScreen({
    super.key,
    required this.product,
  });

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  final DatabaseHelper _db = DatabaseHelper.instance;

  late Product _product;
  List<ProductDefect> _defects = [];
  List<DefectType> _defectTypes = [];

  final TextEditingController _fixableController = TextEditingController();
  final TextEditingController _nonFixableController = TextEditingController();

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _product = widget.product;
    _fixableController.text = _product.fixableQty.toString();
    _nonFixableController.text = _product.nonFixableQty.toString();
    _loadData();
  }

  @override
  void dispose() {
    _fixableController.dispose();
    _nonFixableController.dispose();
    super.dispose();
  }

  /// Load product defects and defect types
  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final defects = await _db.getProductDefects(_product.id!);
      final defectTypes = await _db.getAllDefectTypes();

      setState(() {
        _defects = defects;
        _defectTypes = defectTypes;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _showError('Failed to load data: $e');
    }
  }

  /// Add new defect
  Future<void> _addDefect() async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => _AddDefectDialog(defectTypes: _defectTypes),
    );

    if (result == null) return;

    try {
      final defectType = result['defectType'] as DefectType;
      final qty = result['qty'] as int;

      final defect = ProductDefect(
        productId: _product.id!,
        defectTypeId: defectType.id!,
        qty: qty,
        defectTypeName: defectType.name,
      );

      await _db.insertProductDefect(defect);
      await _loadData();
    } catch (e) {
      _showError('Failed to add defect: $e');
    }
  }

  /// Update defect quantity
  Future<void> _updateDefectQty(ProductDefect defect, int newQty) async {
    if (newQty <= 0) {
      await _deleteDefect(defect);
      return;
    }

    try {
      final updated = defect.copyWith(qty: newQty);
      await _db.updateProductDefect(updated);
      await _loadData();
    } catch (e) {
      _showError('Failed to update defect: $e');
    }
  }

  /// Delete defect
  Future<void> _deleteDefect(ProductDefect defect) async {
    final confirmed = await _showConfirmDialog(
      'Delete Defect',
      'Are you sure you want to delete this defect entry?',
    );

    if (confirmed != true) return;

    try {
      await _db.deleteProductDefect(defect.id!);
      await _loadData();
    } catch (e) {
      _showError('Failed to delete defect: $e');
    }
  }

  /// Update fixable quantity
  Future<void> _updateFixableQty(String value) async {
    final qty = int.tryParse(value) ?? 0;
    _product.fixableQty = qty;
    // Defer save to avoid setState during mouse tracking
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _saveProduct();
    });
  }

  /// Update non-fixable quantity
  Future<void> _updateNonFixableQty(String value) async {
    final qty = int.tryParse(value) ?? 0;
    _product.nonFixableQty = qty;
    // Defer save to avoid setState during mouse tracking
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _saveProduct();
    });
  }

  /// Save product changes to database
  Future<void> _saveProduct() async {
    try {
      await _db.updateProduct(_product);
    } catch (e) {
      _showError('Failed to save: $e');
    }
  }

  /// Check if fixable/non-fixable sum equals total defect quantity
  bool _hasClassificationMismatch() {
    final sum = _product.fixableQty + _product.nonFixableQty;
    return sum != _product.totalDefectQty;
  }

  /// Show error snackbar
  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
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
        title: const Text('Product Details'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Product info card
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _product.displayName,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Category: ${_product.category}',
                            style: const TextStyle(fontSize: 16),
                          ),
                          const Divider(height: 24),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Total Defect Quantity:',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                '${_product.totalDefectQty}',
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.blue,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Defects section
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Defects',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Flexible(
                                child: ElevatedButton.icon(
                                  onPressed: _addDefect,
                                  icon: const Icon(Icons.add, size: 20),
                                  label: const Text('Add'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.blue,
                                    foregroundColor: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          if (_defects.isEmpty)
                            const Center(
                              child: Padding(
                                padding: EdgeInsets.all(24.0),
                                child: Text(
                                  'No defects added yet.\nTap "Add" to add a defect.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.grey,
                                  ),
                                ),
                              ),
                            )
                          else
                            ..._defects
                                .map((defect) => _buildDefectRow(defect)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Fixable/Non-fixable section
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Classification',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Validation warning
                          if (_hasClassificationMismatch())
                            Container(
                              margin: const EdgeInsets.only(bottom: 16),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.amber.withOpacity(0.2),
                                border:
                                    Border.all(color: Colors.amber.shade700),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.info_outline,
                                      color: Colors.amber.shade700),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      'Fixable + Non-fixable must equal Total Defective Products (${_product.totalDefectQty})',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: Colors.amber.shade900,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                          // Fixable quantity
                          TextField(
                            controller: _fixableController,
                            decoration: const InputDecoration(
                              labelText: "Tuzatib bo'ladi (Fixable)",
                              labelStyle: TextStyle(fontSize: 16),
                              border: OutlineInputBorder(),
                              prefixIcon:
                                  Icon(Icons.check_circle, color: Colors.green),
                            ),
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            style: const TextStyle(fontSize: 18),
                            onChanged: _updateFixableQty,
                          ),
                          const SizedBox(height: 16),

                          // Non-fixable quantity
                          TextField(
                            controller: _nonFixableController,
                            decoration: const InputDecoration(
                              labelText: "Tuzatib bo'lmaydi (Non-fixable)",
                              labelStyle: TextStyle(fontSize: 16),
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.cancel, color: Colors.red),
                            ),
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            style: const TextStyle(fontSize: 18),
                            onChanged: _updateNonFixableQty,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  /// Build defect row widget
  Widget _buildDefectRow(ProductDefect defect) {
    final TextEditingController qtyController = TextEditingController(
      text: defect.qty.toString(),
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          // Defect type name
          Expanded(
            flex: 2,
            child: Text(
              defect.defectTypeName ?? 'Unknown',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Quantity input
          SizedBox(
            width: 80,
            child: TextField(
              controller: qtyController,
              decoration: const InputDecoration(
                labelText: 'Qty',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 8,
                ),
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
              ],
              style: const TextStyle(fontSize: 16),
              onChanged: (value) {
                final qty = int.tryParse(value) ?? 0;
                // Defer update to avoid setState during mouse tracking
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  _updateDefectQty(defect, qty);
                });
              },
            ),
          ),
          const SizedBox(width: 8),

          // Delete button
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.red),
            onPressed: () => _deleteDefect(defect),
          ),
        ],
      ),
    );
  }
}

/// Dialog for adding a new defect
class _AddDefectDialog extends StatefulWidget {
  final List<DefectType> defectTypes;

  const _AddDefectDialog({required this.defectTypes});

  @override
  State<_AddDefectDialog> createState() => _AddDefectDialogState();
}

class _AddDefectDialogState extends State<_AddDefectDialog> {
  final DatabaseHelper _db = DatabaseHelper.instance;
  final TextEditingController _qtyController = TextEditingController(text: '1');
  final TextEditingController _customNameController = TextEditingController();

  DefectType? _selectedDefectType;
  bool _isCreatingNew = false;

  @override
  void initState() {
    super.initState();
    if (widget.defectTypes.isNotEmpty) {
      _selectedDefectType = widget.defectTypes.first;
    }
  }

  @override
  void dispose() {
    _qtyController.dispose();
    _customNameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final qty = int.tryParse(_qtyController.text);
    if (qty == null || qty <= 0) {
      _showError('Please enter a valid quantity');
      return;
    }

    DefectType defectType;

    if (_isCreatingNew) {
      final name = _customNameController.text.trim();
      if (name.isEmpty) {
        _showError('Please enter a defect name');
        return;
      }

      try {
        defectType = await _db.getOrCreateDefectType(name);
      } catch (e) {
        _showError('Failed to create defect type: $e');
        return;
      }
    } else {
      if (_selectedDefectType == null) {
        _showError('Please select a defect type');
        return;
      }
      defectType = _selectedDefectType!;
    }

    Navigator.pop(context, {
      'defectType': defectType,
      'qty': qty,
    });
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Defect'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Toggle between existing and new
            Row(
              children: [
                Expanded(
                  child: RadioListTile<bool>(
                    title: const Text('Existing'),
                    value: false,
                    groupValue: _isCreatingNew,
                    onChanged: (value) {
                      // Defer setState to avoid mouse tracker conflicts
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (mounted) {
                          setState(() {
                            _isCreatingNew = value!;
                          });
                        }
                      });
                    },
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
                Expanded(
                  child: RadioListTile<bool>(
                    title: const Text('New'),
                    value: true,
                    groupValue: _isCreatingNew,
                    onChanged: (value) {
                      // Defer setState to avoid mouse tracker conflicts
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (mounted) {
                          setState(() {
                            _isCreatingNew = value!;
                          });
                        }
                      });
                    },
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Defect type selection/creation
            if (_isCreatingNew)
              TextField(
                controller: _customNameController,
                decoration: const InputDecoration(
                  labelText: 'Defect Name',
                  border: OutlineInputBorder(),
                ),
                autofocus: true,
              )
            else
              DropdownButtonFormField<DefectType>(
                value: _selectedDefectType,
                decoration: const InputDecoration(
                  labelText: 'Defect Type',
                  border: OutlineInputBorder(),
                ),
                items: widget.defectTypes.map((type) {
                  return DropdownMenuItem(
                    value: type,
                    child: Text(type.name),
                  );
                }).toList(),
                onChanged: (value) {
                  // Defer setState to avoid mouse tracker conflicts
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted) {
                      setState(() {
                        _selectedDefectType = value;
                      });
                    }
                  });
                },
              ),
            const SizedBox(height: 16),

            // Quantity input
            TextField(
              controller: _qtyController,
              decoration: const InputDecoration(
                labelText: 'Quantity',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('CANCEL'),
        ),
        ElevatedButton(
          onPressed: _submit,
          child: const Text('ADD'),
        ),
      ],
    );
  }
}
