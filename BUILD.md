# Build and Deployment Guide

## Building for Production

### 1. Pre-build Checklist

- [ ] All features tested on real device
- [ ] No debug print statements
- [ ] Error handling in place
- [ ] App icon added (optional)
- [ ] Version number updated in `pubspec.yaml`

### 2. Building Release APK

**Standard Release Build:**
```bash
flutter build apk --release
```

**Optimized for Size (recommended):**
```bash
flutter build apk --release --target-platform android-arm64
```

**Split APKs by Architecture (smallest size):**
```bash
flutter build apk --release --split-per-abi
```

This creates separate APKs:
- `app-armeabi-v7a-release.apk` (32-bit ARM)
- `app-arm64-v8a-release.apk` (64-bit ARM) ← Most common
- `app-x86_64-release.apk` (64-bit x86)

### 3. APK Location

After build, find your APK at:
```
build/app/outputs/flutter-apk/app-release.apk
```

Or for split APKs:
```
build/app/outputs/flutter-apk/app-armeabi-v7a-release.apk
build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
build/app/outputs/flutter-apk/app-x86_64-release.apk
```

### 4. APK Size Optimization

**Current build size:** ~30-40 MB (typical Flutter app)

**To reduce size further:**

1. **Remove unused resources:**
   ```bash
   flutter build apk --release --shrink
   ```

2. **Use App Bundle (for Play Store):**
   ```bash
   flutter build appbundle --release
   ```
   Results in ~15-20 MB download size (Google Play optimizes)

## Deployment Options

### Option 1: Direct APK Distribution (Recommended for Warehouse)

**Advantages:**
- No Google Play Store needed
- No account/fees required
- Instant deployment
- Full control

**Steps:**
1. Build release APK
2. Transfer APK to devices via:
   - USB cable
   - Email attachment
   - Cloud storage (Dropbox, Google Drive)
   - Internal file sharing system
3. Install on each device:
   - Enable "Install from Unknown Sources"
   - Tap APK file to install

### Option 2: Google Play Store (Internal Testing)

**Advantages:**
- Easy updates
- Professional distribution
- User analytics

**Steps:**
1. Create Google Play Developer account ($25 one-time fee)
2. Build app bundle:
   ```bash
   flutter build appbundle --release
   ```
3. Upload to Play Console
4. Set up Internal Testing track
5. Add testers via email
6. Distribute via Play Store link

### Option 3: Firebase App Distribution

**Advantages:**
- Free for small teams
- Easy updates
- Beta testing features

**Steps:**
1. Set up Firebase project
2. Add Firebase to your Flutter app
3. Build APK
4. Upload to Firebase Console
5. Share download link with testers

## Installing on Android Devices

### First-time Installation

1. **Enable Unknown Sources** (varies by Android version):
   - Android 8+: Settings → Apps → Special Access → Install unknown apps → [Your browser/file manager] → Allow
   - Android 7 and below: Settings → Security → Unknown Sources → Enable

2. **Transfer APK** to device

3. **Install**:
   - Open file manager
   - Tap on APK file
   - Tap "Install"
   - Wait for installation
   - Tap "Open"

4. **Grant Permissions**:
   - Allow file access when prompted
   - Required for Excel import/export

### Updating the App

**Method 1: Reinstall APK**
- Same process as first-time installation
- User data is preserved (SQLite database)

**Method 2: In-app Update (requires custom implementation)**
- Can add update checker in future version

## Version Management

### Updating Version Number

Edit `pubspec.yaml`:
```yaml
version: 1.0.0+1
         ↑     ↑
      version  build number
```

- **Version**: User-facing (1.0.0, 1.1.0, 2.0.0)
- **Build number**: Internal (1, 2, 3, 4...)

**Versioning guidelines:**
- `1.0.0` → `1.0.1`: Bug fixes
- `1.0.0` → `1.1.0`: New features
- `1.0.0` → `2.0.0`: Major changes

Update both when releasing new version:
```yaml
version: 1.1.0+2
```

## App Signing (Required for Play Store)

### Generate Keystore

```bash
keytool -genkey -v -keystore d:\Project\new\defect_app\upload-keystore.jks -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

### Configure Signing

Create `android/key.properties`:
```properties
storePassword=<your_store_password>
keyPassword=<your_key_password>
keyAlias=upload
storeFile=d:\\Project\\new\\defect_app\\upload-keystore.jks
```

⚠️ **Important**: Add `key.properties` to `.gitignore` (already done)

## Testing Checklist

Before deployment, test:

- [ ] **Import**: Import Excel with 100+ rows
- [ ] **Performance**: Scroll through product list smoothly
- [ ] **Search**: Search for products
- [ ] **Add Defects**: Add multiple defects to products
- [ ] **Edit**: Edit defect quantities
- [ ] **Delete**: Delete defects
- [ ] **Validation**: Test validation warnings
- [ ] **Export**: Export to Excel
- [ ] **Share**: Share exported file
- [ ] **Permissions**: Grant storage permissions
- [ ] **Offline**: Test with airplane mode on
- [ ] **Data Persistence**: Close and reopen app
- [ ] **Clear Data**: Test clear all data feature

## File Size Reference

**Debug build**: ~60-80 MB (includes debug symbols)
**Release build**: ~30-40 MB (optimized)
**Split APK (arm64)**: ~25-30 MB (most efficient)
**App Bundle**: ~15-20 MB (Play Store only)

## Distribution Checklist

Before distributing to warehouse workers:

- [ ] Build release APK (not debug!)
- [ ] Test APK on real device
- [ ] Prepare installation instructions
- [ ] Prepare sample Excel file
- [ ] Document required permissions
- [ ] Create user guide (see README.md)
- [ ] Set up support channel (email, phone, etc.)

## Maintenance

### Regular Updates

**Monthly:**
- Review user feedback
- Fix critical bugs
- Update dependencies: `flutter pub upgrade`

**Quarterly:**
- Add new features based on feedback
- Performance optimization
- Flutter SDK update

### Monitoring

**Key metrics to track:**
- Number of active installations
- Average products per import
- Common error patterns
- User feedback

## Security Considerations

- ✅ No cloud storage = no data breach risk
- ✅ Local storage only
- ✅ No network permissions required
- ✅ No user authentication needed
- ⚠️ Device loss = data loss (consider adding backup feature)

## Future Enhancements

Consider adding:
- [ ] Automatic database backup to device storage
- [ ] Export to PDF
- [ ] Dark mode
- [ ] Multiple languages
- [ ] Statistics dashboard
- [ ] Barcode scanning
- [ ] Photo attachments

## Troubleshooting Build Issues

**"Gradle build failed"**
```bash
cd android
./gradlew clean
cd ..
flutter clean
flutter pub get
flutter build apk --release
```

**"Out of memory"**
Add to `android/gradle.properties`:
```properties
org.gradle.jvmargs=-Xmx2048m
```

**"SDK version mismatch"**
Check `android/app/build.gradle`:
- `compileSdkVersion` should be 34
- `minSdkVersion` should be 21
- `targetSdkVersion` should be 34

## Support

For build issues:
- Check Flutter documentation: https://flutter.dev/docs
- Run `flutter doctor` to diagnose issues
- Check `flutter doctor -v` for detailed info

---

**Ready to Deploy?** Follow the steps above and your app will be running on warehouse devices in no time! 🚀
