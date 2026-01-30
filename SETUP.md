# Zwift Data Viewer - Setup Guide

Complete setup instructions for getting Zwift Data Viewer running on your machine.

## Table of Contents
- [Prerequisites](#prerequisites)
- [Quick Start](#quick-start)
- [Detailed Setup](#detailed-setup)
- [Configuration](#configuration)
- [Troubleshooting](#troubleshooting)

## Prerequisites

### Required Software

1. **Flutter SDK** (version 3.0.0 or higher)
   - Download from: https://flutter.dev/docs/get-started/install
   - Follow the installation guide for your platform (macOS, Windows, Linux)
   - Verify installation: `flutter doctor`

2. **Dart SDK** (version 2.17.0 or higher)
   - Included with Flutter SDK
   - Verify: `dart --version`

3. **Git**
   - Download from: https://git-scm.com/downloads
   - Verify: `git --version`

### Platform-Specific Requirements

#### For Android Development
- Android Studio (or Android SDK via command line)
- Java Development Kit (JDK) 17 or higher
- Android SDK Platform-Tools
- Android Emulator or physical device

#### For iOS Development (macOS only)
- Xcode 14.0 or higher
- CocoaPods: `sudo gem install cocoapods`
- iOS Simulator or physical device
- Apple Developer account (for device testing)

## Quick Start

### Automated Setup

```bash
# 1. Clone the repository with submodules
git clone --recurse-submodules https://github.com/themotleycoder/zwiftdataviewer.git
cd zwiftdataviewer

# 2. Run the setup script
chmod +x scripts/setup.sh
./scripts/setup.sh

# 3. Edit credentials (see Configuration section below)
# Edit lib/secrets.dart with your Strava API credentials

# 4. Run the app
flutter run
```

## Detailed Setup

### Step 1: Clone the Repository

```bash
git clone --recurse-submodules https://github.com/themotleycoder/zwiftdataviewer.git
cd zwiftdataviewer
```

**Note**: The `--recurse-submodules` flag is important as this project depends on the `stravaapi` submodule.

If you forgot to use `--recurse-submodules`, initialize it manually:
```bash
git submodule update --init --recursive
```

### Step 2: Install Dependencies

```bash
flutter pub get
```

This will download all required Flutter packages.

### Step 3: Configuration Files Setup

#### Manual Setup (if not using setup script)

1. **Create `lib/secrets.dart`**
   ```bash
   cp lib/secrets.dart.example lib/secrets.dart
   ```

2. **Create Android configuration**
   ```bash
   cp android/key.properties.example android/key.properties
   cp android/local.properties.example android/local.properties
   ```

3. **Create iOS configuration**
   ```bash
   cp ios/Flutter/Debug.xcconfig.example ios/Flutter/Debug.xcconfig
   cp ios/Flutter/Release.xcconfig.example ios/Flutter/Release.xcconfig
   cp ios/Flutter/Profile.xcconfig.example ios/Flutter/Profile.xcconfig
   ```

### Step 4: Configure API Credentials

#### Required: Strava API Credentials

1. Go to https://www.strava.com/settings/api
2. Click "Create App" (or use an existing app)
3. Fill in the application details:
   - **Application Name**: "My Zwift Data Viewer" (or your preferred name)
   - **Category**: Choose appropriate category
   - **Website**: Your website or `http://localhost`
   - **Authorization Callback Domain**: `localhost`
4. Click "Create"
5. Copy your **Client ID** and **Client Secret**
6. Edit `lib/secrets.dart`:
   ```dart
   static const String _clientId = 'YOUR_CLIENT_ID_HERE';
   static const String _clientSecret = 'YOUR_CLIENT_SECRET_HERE';
   ```

**See [docs/setup/CREDENTIALS_SETUP.md](docs/setup/CREDENTIALS_SETUP.md) for detailed screenshots and instructions.**

#### Optional: Additional Services

- **Google Maps** (for map visualization): See [docs/setup/CREDENTIALS_SETUP.md](docs/setup/CREDENTIALS_SETUP.md#google-maps)
- **Gemini AI** (for AI recommendations): See [docs/features/ai-integration.md](docs/features/ai-integration.md)

### Step 5: Verify Configuration

```bash
flutter analyze
```

This should complete without errors (warnings are okay).

### Step 6: Run the App

#### On Simulator/Emulator
```bash
flutter run
```

Flutter will automatically select an available device. If multiple devices are available:
```bash
flutter devices              # List available devices
flutter run -d <device_id>   # Run on specific device
```

#### On Physical Device

**Android:**
1. Enable Developer Options on your device
2. Enable USB Debugging
3. Connect via USB
4. Run: `flutter run`

**iOS:**
1. Connect your device
2. Open Xcode and set up development team
3. Run: `flutter run`

## Configuration

### Environment-Specific Configuration

The app supports three build modes:
- **Debug**: Development with hot reload
- **Profile**: Performance profiling
- **Release**: Production build

### Feature Toggles

The app automatically detects which features are configured:

- If Google Maps key is not set → Map visualizations disabled
- If Gemini AI key is not set → AI recommendations disabled

You'll see warnings in the console for unconfigured optional features.

## Troubleshooting

### Common Issues

#### Issue: "Flutter command not found"
**Solution**: Add Flutter to your PATH. See Flutter installation guide.

#### Issue: "Strava API credentials not configured"
**Solution**:
1. Ensure `lib/secrets.dart` exists (copy from `lib/secrets.dart.example`)
2. Replace placeholder values with your actual credentials
3. Restart the app

#### Issue: "Submodule 'stravaapi' not found"
**Solution**:
```bash
git submodule update --init --recursive
```

#### Issue: Android build fails with signing errors
**Solution**:
1. For debug builds, signing is not required
2. For release builds, generate a keystore (see Android setup below)

#### Issue: iOS build fails with CocoaPods error
**Solution**:
```bash
cd ios
pod repo update
pod install
cd ..
flutter clean
flutter run
```

#### Issue: "Gradle build failed" on Android
**Solution**:
```bash
cd android
./gradlew clean
cd ..
flutter clean
flutter pub get
flutter run
```

### Android Release Build Setup

To build release APKs, you need to generate a keystore:

```bash
keytool -genkey -v -keystore android/keystore/release-keystore.jks \
  -alias release -keyalg RSA -keysize 2048 -validity 10000

# Follow the prompts to set passwords
# Update android/key.properties with your keystore password
```

See [docs/setup/CREDENTIALS_SETUP.md#android-signing](docs/setup/CREDENTIALS_SETUP.md#android-signing) for details.

### Android Release Build with Environment Variables

For automated builds (CI/CD) or if you prefer using environment variables instead of key.properties:

```bash
# Set environment variables
export KEYSTORE_PASSWORD="your_keystore_password"
export KEY_ALIAS="release"
export KEY_PASSWORD="your_key_password"

# Build release APK
flutter build apk --release

# Or build App Bundle for Play Store
flutter build appbundle --release
```

The build system will automatically use these environment variables if `android/key.properties` is not present.

### Development Environment Setup (macOS)

If you encounter permission issues with Android Studio or the Android SDK on macOS:

1. **Fix Android SDK permissions**:
   ```bash
   sudo chown -R $(whoami) ~/Library/Android/sdk
   chmod -R u+rwx ~/Library/Android/sdk
   ```

2. **Fix Gradle cache permissions**:
   ```bash
   sudo chown -R $(whoami) ~/.gradle
   chmod -R u+rwx ~/.gradle
   ```

3. **Clear Flutter build cache** (if needed):
   ```bash
   flutter clean
   flutter pub get
   ```

4. **Verify permissions**:
   ```bash
   ls -la ~/Library/Android/sdk
   # Should show your username as owner
   ```

### iOS Release Build Setup

1. Open `ios/Runner.xcworkspace` in Xcode
2. Select your development team under "Signing & Capabilities"
3. Configure bundle identifier if needed
4. Build from Xcode or run: `flutter build ios --release`

See [docs/setup/CREDENTIALS_SETUP.md#ios-signing](docs/setup/CREDENTIALS_SETUP.md#ios-signing) for details.

## Verifying Installation

### Check Flutter Environment

```bash
flutter doctor -v
```

Should show all green checkmarks (or provide instructions for fixing issues).

### Check Dependencies

```bash
flutter pub deps
```

Verify all packages are resolved correctly.

### Run Tests

```bash
flutter test
```

Basic tests should pass.

## First Run

On first run, the app will:
1. Initialize local SQLite database
2. Prompt for Strava authentication
3. Sync your activities (may take a few minutes for large activity histories)
4. Display your activity dashboard

## Getting Help

- **Setup Issues**: Check [Troubleshooting](#troubleshooting) above
- **API Configuration**: See [docs/setup/CREDENTIALS_SETUP.md](docs/setup/CREDENTIALS_SETUP.md)
- **GitHub Issues**: https://github.com/themotleycoder/zwiftdataviewer/issues
- **GitHub Discussions**: https://github.com/themotleycoder/zwiftdataviewer/discussions

## Next Steps

- Read [docs/architecture.md](docs/architecture.md) to understand the codebase
- See [CONTRIBUTING.md](CONTRIBUTING.md) to contribute
- Check [docs/features/](docs/features/) for feature-specific documentation
