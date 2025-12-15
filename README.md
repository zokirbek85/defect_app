# Warehouse Defect Analyzer

A production-ready offline Android app built with Flutter for warehouse workers to analyze defective products from Excel files and export grouped defect reports.

## Features

- **Fully Offline**: Works completely offline using local SQLite database
- **Excel Import**: Import product data from .xlsx files (supports 2000+ rows)
- **Defect Management**: Track and categorize product defects
- **Auto-save**: All changes automatically saved to local database
- **Search & Filter**: Easily find products with searchable list
- **Validation**: Real-time validation of defect quantities
- **Excel Export**: Export detailed defect reports with grouping
- **Large UI**: Touch-friendly interface optimized for warehouse workers

## Tech Stack

- **Flutter**: Cross-platform framework (optimized for Android)
- **sqflite**: Local SQLite database for offline storage
- **excel**: Excel file parsing and generation
- **file_picker**: Native file picker integration
- **share_plus**: File sharing functionality

## Installation

### Prerequisites

- Flutter SDK (3.0.0 or higher)
- Android Studio or VS Code with Flutter extensions
- Android device or emulator (API 21+)

### Setup Steps

1. **Clone the repository** (or extract the project files)

2. **Install dependencies**:
   ```bash
   flutter pub get
   ```

3. **Run the app**:
   ```bash
   flutter run
   ```

4. **Build APK for distribution**:
   ```bash
   flutter build apk --release
   ```

   The APK will be located at: `build/app/outputs/flutter-apk/app-release.apk`

## Usage Guide

### 1. Import Excel File

- Tap **"IMPORT EXCEL"** on the home screen
- Select an Excel (.xlsx) file from your device
- The file must contain these columns:
  - `brand`: Product brand name
  - `category`: Product category
  - `product_name`: Name of the product
  - `size`: Product size
  - `defect_qty`: Number of defective items

- Products are automatically grouped by (brand, category, product_name, size)
- Duplicate rows are summed together

### 2. View Products

- Tap **"VIEW PRODUCTS"** to see all imported products
- Use the search bar to filter products
- Products with validation issues are highlighted in red
- Tap any product to view details

### 3. Manage Defects

In the product detail screen:

- **Add Defects**: Tap "Add" to create a new defect entry
  - Choose from existing defect types or create a custom one
  - Enter the quantity for this defect
  
- **Edit Defects**: Change the quantity in any defect field
  - Changes are auto-saved immediately
  
- **Delete Defects**: Tap the delete icon to remove a defect

- **Set Classification**: Enter fixable and non-fixable quantities

### 4. Validation Rules

The app validates:

- Sum of all defect quantities must equal the total defect quantity
- Fixable + Non-fixable quantities cannot exceed total defects
- Warnings are displayed when validation fails

### 5. Export Report

- Tap **"EXPORT TO EXCEL"** on the home screen
- The report is saved to your Downloads folder
- You can share the file using the share dialog
- Report format includes:
  - Grouped by product
  - All defect types listed
  - Fixable/Non-fixable quantities
  - Uzbek column names for warehouse compatibility

## Database Schema

### Products Table
- `id`: Primary key
- `brand`: Product brand
- `category`: Product category
- `productName`: Product name
- `size`: Product size
- `totalDefectQty`: Total defective items
- `fixableQty`: Number of fixable items
- `nonFixableQty`: Number of non-fixable items

### DefectTypes Table
- `id`: Primary key
- `name`: Defect type name
- `isDefault`: Whether it's a preloaded default type

### ProductDefects Table
- `id`: Primary key
- `productId`: Foreign key to Products
- `defectTypeId`: Foreign key to DefectTypes
- `qty`: Quantity of this defect

## Default Defect Types

The app preloads these common defect types (Uzbek warehouse terminology):

1. doshechka
2. burchak ko'chgan
3. qoplama ko'chgan
4. yon stoevoy
5. kabel singan
6. panel buzilgan
7. tutqich yo'q
8. chizilgan
9. yorilib ketgan
10. ranglar mos emas

## File Structure

```
lib/
├── main.dart                           # App entry point
├── models/                             # Data models
│   ├── product.dart                    # Product model
│   ├── defect_type.dart               # Defect type model
│   └── product_defect.dart            # Product defect model
├── database/                           # Database layer
│   └── database_helper.dart           # SQLite operations
├── services/                           # Business logic
│   ├── excel_import_service.dart      # Excel import logic
│   └── excel_export_service.dart      # Excel export logic
└── screens/                            # UI screens
    ├── home_screen.dart               # Main screen
    ├── product_list_screen.dart       # Product list
    └── product_detail_screen.dart     # Product details & defect management
```

## Customization

### Adding More Default Defect Types

Edit `lib/database/database_helper.dart` and modify the `_preloadDefectTypes` method:

```dart
Future _preloadDefectTypes(Database db) async {
  final defaultDefects = [
    'doshechka',
    'burchak ko\'chgan',
    // Add your custom defect types here
  ];
  // ...
}
```

### Changing Excel Column Names

Edit `lib/services/excel_import_service.dart` in the `_parseHeaderRow` method to recognize different column names.

### Modifying UI

All screens are in the `lib/screens/` directory. The app uses Material Design 3 with large touch targets suitable for warehouse environments.

## Performance Optimization

- Batch database inserts for importing large datasets
- Indexed database queries for fast searches
- Efficient list rendering with ListView.builder
- Auto-save with debouncing to reduce database writes

## Troubleshooting

### Import Fails

- Ensure Excel file has all required columns
- Check that column names match (case-insensitive)
- Verify file is .xlsx format (not .xls)

### Export Fails

- Check storage permissions are granted
- Ensure there's enough storage space
- Try clearing app data and reimporting

### App Crashes

- Check Android API level (minimum 21)
- Clear app data and restart
- Rebuild the app: `flutter clean && flutter build apk`

## Permissions

The app requires these Android permissions:

- `READ_EXTERNAL_STORAGE`: To import Excel files
- `WRITE_EXTERNAL_STORAGE`: To export reports (Android 12 and below)
- `MANAGE_EXTERNAL_STORAGE`: For file access on Android 11+

## Future Enhancements

Potential improvements:

- Barcode scanning for product identification
- Photo attachments for defects
- Multi-language support
- Cloud sync option (while maintaining offline capability)
- Statistics and analytics dashboard
- PDF report generation

## License

This project is provided as-is for warehouse defect analysis purposes.

## Support

For issues or questions, please check:

1. The troubleshooting section above
2. Flutter documentation: https://flutter.dev/docs
3. sqflite documentation: https://pub.dev/packages/sqflite

---

**Built with Flutter** 💙
