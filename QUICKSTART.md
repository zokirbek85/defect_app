# Quick Start Guide

## Getting Started in 5 Minutes

### 1. Prerequisites

- Flutter SDK installed (check with `flutter doctor`)
- Android device or emulator connected
- USB debugging enabled on your Android device

### 2. Run the App

```bash
# Navigate to project directory
cd d:\Project\new\defect_app

# Install dependencies (if not already done)
flutter pub get

# Connect your Android device or start emulator
# Then run:
flutter run
```

The app will install and launch on your device!

### 3. Test the App

**Create a Test Excel File:**

1. Open Excel or Google Sheets
2. Create these columns: `brand`, `category`, `product_name`, `size`, `defect_qty`
3. Add a few sample rows:

```
brand     | category  | product_name | size | defect_qty
Samsung   | TV        | Smart TV     | 55"  | 10
LG        | Fridge    | Side by Side | 600L | 5
```

4. Save as `.xlsx` and transfer to your Android device

**Use the App:**

1. Tap **"IMPORT EXCEL"**
2. Select your test file
3. Tap **"VIEW PRODUCTS"**
4. Select a product to add defects
5. Add defects and set fixable/non-fixable quantities
6. Return to home and tap **"EXPORT TO EXCEL"**
7. Share or view the exported report

## Building Release APK

To create an APK for distribution:

```bash
flutter build apk --release
```

The APK will be at: `build/app/outputs/flutter-apk/app-release.apk`

Transfer this file to any Android device (API 21+) and install.

## Common Commands

```bash
# Run in debug mode
flutter run

# Run in release mode
flutter run --release

# Check for issues
flutter analyze

# Clean build files
flutter clean

# Rebuild after clean
flutter pub get
flutter run

# Check connected devices
flutter devices

# View logs
flutter logs
```

## Project Structure at a Glance

```
lib/
├── main.dart                      # App entry point
├── models/                        # Data classes
├── database/                      # SQLite operations
├── services/                      # Import/export logic
└── screens/                       # UI pages
    ├── home_screen.dart          # Main screen
    ├── product_list_screen.dart  # Product list
    └── product_detail_screen.dart # Defect management
```

## Features Overview

✅ **Fully Offline** - No internet required  
✅ **Excel Import** - Parse .xlsx files with 2000+ rows  
✅ **Auto-grouping** - Combines duplicate products  
✅ **Defect Tracking** - Add, edit, delete defects  
✅ **Auto-save** - All changes saved immediately  
✅ **Validation** - Real-time quantity checks  
✅ **Search** - Find products quickly  
✅ **Excel Export** - Generate grouped reports  
✅ **Share** - Export and share via any app  

## Troubleshooting

**"No connected devices"**
- Enable USB debugging on your Android device
- Connect via USB cable
- Run `flutter devices` to check

**"Build failed"**
- Run `flutter clean`
- Run `flutter pub get`
- Try again with `flutter run`

**"Cannot import Excel"**
- Ensure file is .xlsx format
- Check column names match required format
- Verify file has header row

**App is slow with large files**
- The app handles 2000-2500 rows efficiently
- If importing more, consider splitting the file
- Performance is optimized with database indexing

## Next Steps

1. **Customize Defect Types**: Edit `lib/database/database_helper.dart` to add more default defect types
2. **Modify UI**: All screens are in `lib/screens/` - easy to customize
3. **Add Features**: The codebase is well-commented and modular
4. **Deploy**: Build release APK and distribute to warehouse workers

## Support

See the main [README.md](README.md) for:
- Detailed feature documentation
- Excel file format specification
- Database schema
- Performance optimization tips
- Complete troubleshooting guide

## Important Notes

⚠️ **Storage Permissions**: The app requests storage permissions on first run - make sure to grant them

⚠️ **Data Persistence**: All data is stored locally in SQLite - no cloud backup by default

⚠️ **File Location**: Exported files are saved to Downloads folder on Android

✨ **Pro Tip**: Use the "Clear All Data" button to reset the database when testing with different datasets
