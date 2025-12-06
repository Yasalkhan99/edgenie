# Building APK - Step by Step

## Quick Build Commands

### Option 1: Debug APK (Fast, for testing)
```bash
cd C:\Users\User\Documents\edgenie_app
C:\src\flutter_windows_3.38.3-stable\flutter\bin\flutter.bat build apk --debug
```

Location: `build\app\outputs\flutter-apk\app-debug.apk`
Size: ~50-60 MB

### Option 2: Release APK (Optimized, smaller size)
```bash
cd C:\Users\User\Documents\edgenie_app
C:\src\flutter_windows_3.38.3-stable\flutter\bin\flutter.bat build apk --release
```

Location: `build\app\outputs\flutter-apk\app-release.apk`
Size: ~20-25 MB

### Option 3: Split APKs (Smallest, per architecture)
```bash
cd C:\Users\User\Documents\edgenie_app
C:\src\flutter_windows_3.38.3-stable\flutter\bin\flutter.bat build apk --split-per-abi
```

Generates 3 APKs:
- `app-armeabi-v7a-release.apk` (~15 MB) - for older phones
- `app-arm64-v8a-release.apk` (~18 MB) - for modern phones
- `app-x86_64-release.apk` (~20 MB) - for emulators

## Before Building

Make sure you've:
1. ✅ Added Supabase credentials to `lib\core\config\supabase_config.dart`
2. ✅ Run `flutter pub get`
3. ✅ Created and populated Supabase database

## Installation on Phone

### Method 1: USB Transfer
1. Connect phone to PC
2. Copy APK to phone's Download folder
3. On phone: Settings > Security > Enable "Unknown Sources"
4. Use file manager to find and tap the APK
5. Tap "Install"

### Method 2: ADB Install
```bash
# Enable USB Debugging on phone first
# Connect phone to PC
adb devices
adb install build\app\outputs\flutter-apk\app-release.apk
```

### Method 3: Share via Cloud
1. Upload APK to Google Drive / Dropbox
2. Share link with yourself
3. Open link on phone
4. Download and install

## Troubleshooting Build Issues

### Error: "Building with plugins requires symlink support"
**Solution**: Enable Developer Mode
```
1. Press Win + I to open Settings
2. Go to Update & Security > For Developers
3. Enable "Developer Mode"
4. Restart your terminal
```

Or ignore - the build will still work!

### Error: "Gradle build failed"
**Solution**:
```bash
cd android
.\gradlew clean
cd ..
flutter clean
flutter pub get
flutter build apk --release
```

### Error: "License not accepted"
**Solution**:
```bash
flutter doctor --android-licenses
# Press 'y' to accept all
```

### Error: "SDK not found"
**Solution**: Run `flutter doctor` and fix any issues

## Build Variants

### Debug (Development)
- Large file size
- Includes debugging tools
- Not optimized
- Fast to build
```bash
flutter build apk --debug
```

### Release (Production)
- Optimized code
- Smaller size
- No debugging
- Takes longer to build
```bash
flutter build apk --release
```

### Profile (Testing performance)
```bash
flutter build apk --profile
```

## Signing APK (For Production)

For a production app, you should sign with your own keystore:

### 1. Create Keystore
```bash
keytool -genkey -v -keystore C:\Users\User\edgenie-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias edgenie
```

### 2. Create key.properties
Create `android\key.properties`:
```properties
storePassword=your_store_password
keyPassword=your_key_password
keyAlias=edgenie
storeFile=C:\\Users\\User\\edgenie-keystore.jks
```

### 3. Update build.gradle.kts
Add before `android {`:
```kotlin
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}
```

Add in `android { signingConfigs {`:
```kotlin
signingConfigs {
    create("release") {
        keyAlias = keystoreProperties["keyAlias"] as String
        keyPassword = keystoreProperties["keyPassword"] as String
        storeFile = file(keystoreProperties["storeFile"] as String)
        storePassword = keystoreProperties["storePassword"] as String
    }
}
```

Update `buildTypes`:
```kotlin
release {
    signingConfig = signingConfigs.getByName("release")
    minifyEnabled = true
    shrinkResources = true
}
```

### 4. Build signed APK
```bash
flutter build apk --release
```

## Checking APK Size

```bash
# Windows
dir build\app\outputs\flutter-apk\app-release.apk

# Check details
flutter build apk --analyze-size
```

## Testing APK

Before sharing:
1. Install on your phone
2. Test all features:
   - Sign up / Login
   - Select subjects
   - Take a quiz
   - View results
   - Check progress
   - Test profile
3. Check on different screen sizes if possible
4. Test on slow internet connection

## Publishing (Future)

To publish on Play Store:
1. Create app bundle (not APK):
```bash
flutter build appbundle --release
```

2. Upload to Play Console: `build\app\outputs\bundle\release\app-release.aab`

## Quick Reference

| Command | Output | Use Case |
|---------|--------|----------|
| `flutter build apk --debug` | Debug APK | Quick testing |
| `flutter build apk --release` | Release APK | Production/Sharing |
| `flutter build apk --split-per-abi` | 3 APKs | Smallest size |
| `flutter build appbundle` | AAB file | Play Store |

## After Building

Your APK is ready when you see:
```
✓ Built build\app\outputs\flutter-apk\app-release.apk (XX.XMB)
```

Find it at:
```
C:\Users\User\Documents\edgenie_app\build\app\outputs\flutter-apk\app-release.apk
```

Now install and share! 🚀

