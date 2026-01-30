# API Credentials Setup Guide

Complete guide for obtaining and configuring all API credentials needed for Zwift Data Viewer.

## Overview

Zwift Data Viewer requires different API credentials depending on which features you want to use:

- **✅ Required**: Strava API (core functionality)
- **Optional**: Google Maps (map visualization)
- **Optional**: Gemini AI (route recommendations)

## Strava API Setup (Required)

Strava API credentials are required for the app to function. Follow these steps carefully:

### Step 1: Create Strava API Application

1. **Go to Strava API Settings**
   - Visit: https://www.strava.com/settings/api
   - Log in with your Strava account

2. **Create a New Application**
   - Click "Create App" (or "My API Application" if you have existing apps)
   - Fill in the application details:
     - **Application Name**: `Zwift Data Viewer` (or your preferred name)
     - **Category**: Choose the most appropriate (e.g., "Training")
     - **Club**: Leave blank unless you have a specific club
     - **Website**: `http://localhost` (or your actual website)
     - **Application Description**: Brief description of your usage
     - **Authorization Callback Domain**: `localhost`
       - **Important**: For production apps, use your actual domain
       - For development, `localhost` works fine

3. **Accept Terms**
   - Read and accept the Strava API Agreement
   - Click "Create"

### Step 2: Get Your Credentials

After creating the application, you'll see:
- **Client ID**: A numeric ID (e.g., `51015`)
- **Client Secret**: A long hexadecimal string (e.g., `abc123def456...`)

**Keep these credentials secure!**

### Step 3: Configure in App

1. **Edit `lib/secrets.dart`**:
   ```dart
   static const String _clientId = '51015';  // Replace with YOUR Client ID
   static const String _clientSecret = 'abc123def456...';  // Replace with YOUR Client Secret
   ```

2. **Save the file**

3. **Verify**: The app should now authenticate with Strava successfully

### Strava API Limits

Be aware of Strava's rate limits:
- **200 requests per 15 minutes**
- **2,000 requests per day**

The app handles these limits automatically with retry logic.

## Google Maps API Setup (Optional)

Google Maps enables route visualization on maps. If you don't need maps, skip this section.

### Step 1: Create Google Cloud Project

1. **Go to Google Cloud Console**
   - Visit: https://console.cloud.google.com/
   - Sign in with your Google account

2. **Create New Project**
   - Click "Select a project" → "New Project"
   - **Project name**: `Zwift Data Viewer` (or your preference)
   - **Organization**: Leave default or select your organization
   - Click "Create"

### Step 2: Enable Maps SDK

1. **Navigate to APIs & Services**
   - Left sidebar → "APIs & Services" → "Library"

2. **Enable Required APIs**:
   - Search for "Maps SDK for Android" → Enable
   - Search for "Maps SDK for iOS" → Enable

### Step 3: Create API Credentials

1. **Go to Credentials**
   - Left sidebar → "APIs & Services" → "Credentials"
   - Click "Create Credentials" → "API Key"

2. **Your API key is created**
   - Copy the API key (e.g., `AIzaSyABC123...`)
   - Click "Restrict Key" (recommended for security)

### Step 4: Restrict API Key (Recommended)

**Application Restrictions:**
1. Select "Android apps"
2. Add package name: `com.motleycoder.zwiftdataviewer`
3. Get SHA-1 certificate fingerprint:
   ```bash
   # For debug builds
   keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android

   # For release builds (use your release keystore)
   keytool -list -v -keystore android/keystore/release-keystore.jks -alias release
   ```
4. Add the SHA-1 fingerprint to the restrictions

5. For iOS:
   - Add "iOS apps" restriction
   - Add your iOS Bundle ID (found in `ios/Runner/Info.plist`)

**API Restrictions:**
- Select "Restrict key"
- Check:
  - Maps SDK for Android
  - Maps SDK for iOS
- Click "Save"

### Step 5: Configure in App

**For Android:**
Edit `android/local.properties`:
```properties
googleMapsApiKey=AIzaSyABC123...
```

**For iOS:**
Edit `ios/Flutter/Debug.xcconfig`, `Release.xcconfig`, and `Profile.xcconfig`:
```
GOOGLE_MAPS_API_KEY = AIzaSyABC123...
```

**For Dart code:**
Edit `lib/secrets.dart`:
```dart
static const String _googleMapsApiKey = 'AIzaSyABC123...';
```

### Google Maps Billing

Google Maps requires a billing account:
- **Free tier**: $200 monthly credit (covers ~28,000 map loads)
- Set up billing alerts to avoid unexpected charges
- See: https://cloud.google.com/maps-platform/pricing

## Google Gemini AI Setup (Optional)

Gemini AI powers intelligent route recommendations. If you don't need this, skip this section.

### Step 1: Get API Key

1. **Go to Google AI Studio**
   - Visit: https://aistudio.google.com/app/apikey
   - Sign in with your Google account

2. **Create API Key**
   - Click "Create API Key"
   - Select a Google Cloud project (or create new)
   - Copy your API key (e.g., `AIzaSyDEF456...`)

### Step 2: Configure in App

Edit `lib/secrets.dart`:
```dart
class GeminiConfig {
  static const String apiKey = 'AIzaSyDEF456...';
  static const String model = 'gemini-2.0-flash-exp';  // or 'gemini-2.5-pro'
}
```

### Gemini API Limits

Free tier limits:
- **15 requests per minute**
- **1,500 requests per day**
- **1 million tokens per day**

The app handles rate limiting gracefully and falls back to algorithmic recommendations.

See [AI Integration Guide](../features/ai-integration.md) for more details.

## Android Signing (For Release Builds)

Required only if you want to build release APKs or publish to Play Store.

### Generate Keystore

```bash
# Create keystore directory
mkdir -p android/keystore

# Generate keystore
keytool -genkey -v -keystore android/keystore/release-keystore.jks \
  -alias release -keyalg RSA -keysize 2048 -validity 10000

# You'll be prompted for:
# - Keystore password (choose a strong password)
# - Key password (can be same as keystore password)
# - Your name, organization, etc.
```

**IMPORTANT**:
- Store your keystore password securely (use a password manager)
- **Never commit** `android/keystore/release-keystore.jks` to git
- Back up your keystore - if you lose it, you can't update your app

### Configure Signing

Edit `android/key.properties`:
```properties
storePassword=YOUR_KEYSTORE_PASSWORD
keyPassword=YOUR_KEY_PASSWORD
keyAlias=release
storeFile=../keystore/release-keystore.jks
```

**For CI/CD**: Use environment variables instead:
```bash
export KEYSTORE_PASSWORD='your_password'
export KEY_PASSWORD='your_password'
export KEY_ALIAS='release'
```

## iOS Signing (For Release Builds)

Required only if you want to build for physical iOS devices or publish to App Store.

### Step 1: Apple Developer Account

- Required for device testing and App Store distribution
- Free account: Device testing only
- Paid account ($99/year): App Store publishing

### Step 2: Configure Signing in Xcode

1. Open `ios/Runner.xcworkspace` in Xcode
2. Select "Runner" project in left sidebar
3. Go to "Signing & Capabilities" tab
4. Check "Automatically manage signing"
5. Select your **Team** from dropdown
6. Xcode will create/provision certificates automatically

### Step 3: Bundle Identifier

- Default: `com.motleycoder.zwiftdataviewer`
- Change if needed in Xcode under "General" tab
- Must be unique if publishing to App Store

## Verification

After configuring credentials:

### Test Strava Connection
```bash
flutter run
# App should prompt for Strava login
# Complete OAuth flow
# Activities should sync
```

### Test Optional Features
```bash
flutter run
# Check console output for:
# - "⚠️ Google Maps not configured" (if not set up)
# - "⚠️ Gemini AI not configured" (if not set up)
```

### Check Configuration
```bash
flutter analyze
# Should pass without credential-related errors
```

## Troubleshooting

### "Strava API credentials not configured"
- Ensure `lib/secrets.dart` exists (copy from `.example`)
- Replace `YOUR_STRAVA_CLIENT_ID` and `YOUR_STRAVA_CLIENT_SECRET` with actual values
- Restart the app

### "Unauthorized" error from Strava
- Verify your Client ID and Secret are correct
- Check Authorization Callback Domain is set to `localhost`
- Ensure your Strava API app is not suspended

### Google Maps not showing
- Verify API key is correct
- Check that Maps SDK for Android/iOS is enabled
- Verify API key restrictions allow your package/bundle ID
- Check billing is enabled on Google Cloud

### Gemini AI not working
- Verify API key is correct
- Check rate limits (15 requests/minute)
- See logs for specific error messages
- App will fallback to algorithmic recommendations

## Security Best Practices

1. **Never commit secrets to git**
   - `lib/secrets.dart` is in `.gitignore`
   - Always use `.example` files as templates

2. **Restrict API keys**
   - Use package/bundle ID restrictions
   - Use API restrictions (only enable needed APIs)
   - Set up billing alerts

3. **Rotate compromised keys**
   - If you accidentally commit keys, rotate them immediately
   - GitHub secret scanning will alert you

4. **Use environment variables for CI/CD**
   - Never hardcode credentials in CI/CD configs
   - Use GitHub Secrets or similar

## Getting Help

- **Issues with setup**: Open a GitHub issue
- **Strava API questions**: See [Strava API Docs](https://developers.strava.com/)
- **Google Maps questions**: See [Maps Platform Docs](https://developers.google.com/maps)
- **Gemini AI questions**: See [Gemini API Docs](https://ai.google.dev/)
