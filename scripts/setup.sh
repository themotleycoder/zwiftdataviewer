#!/bin/bash
# Setup script for Zwift Data Viewer development environment
set -e

echo "🚀 Zwift Data Viewer Setup"
echo "=========================="
echo ""

# Check Flutter installation
if ! command -v flutter &> /dev/null; then
    echo "❌ Flutter not found. Please install Flutter first."
    echo "   Visit: https://flutter.dev/docs/get-started/install"
    exit 1
fi

echo "✅ Flutter found: $(flutter --version | head -n 1)"
echo ""

# Initialize submodule (will be added later)
if [ -f ".gitmodules" ]; then
    echo "📦 Initializing stravaapi submodule..."
    git submodule update --init --recursive
    echo "✅ Submodule initialized"
    echo ""
fi

# Setup configuration files
echo "📝 Setting up configuration files..."
echo ""

if [ ! -f "lib/secrets.dart" ]; then
    cp lib/secrets.dart.example lib/secrets.dart
    echo "✅ Created lib/secrets.dart from template"
    echo "   ⚠️  IMPORTANT: Edit this file with your actual API credentials"
else
    echo "⏭️  lib/secrets.dart already exists (skipping)"
fi

if [ ! -f "android/key.properties" ]; then
    cp android/key.properties.example android/key.properties
    echo "✅ Created android/key.properties from template"
else
    echo "⏭️  android/key.properties already exists (skipping)"
fi

if [ ! -f "android/local.properties" ]; then
    cp android/local.properties.example android/local.properties
    echo "✅ Created android/local.properties from template"
else
    echo "⏭️  android/local.properties already exists (skipping)"
fi

if [ ! -f "ios/Flutter/Debug.xcconfig" ]; then
    cp ios/Flutter/Debug.xcconfig.example ios/Flutter/Debug.xcconfig
    echo "✅ Created ios/Flutter/Debug.xcconfig from template"
fi

if [ ! -f "ios/Flutter/Release.xcconfig" ]; then
    cp ios/Flutter/Release.xcconfig.example ios/Flutter/Release.xcconfig
    echo "✅ Created ios/Flutter/Release.xcconfig from template"
fi

if [ ! -f "ios/Flutter/Profile.xcconfig" ]; then
    cp ios/Flutter/Profile.xcconfig.example ios/Flutter/Profile.xcconfig
    echo "✅ Created ios/Flutter/Profile.xcconfig from template"
fi

echo ""
echo "📦 Installing dependencies..."
flutter pub get

echo ""
echo "🎉 Setup complete!"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "Next steps:"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "1. Edit lib/secrets.dart with your Strava API credentials"
echo "   Get credentials from: https://www.strava.com/settings/api"
echo ""
echo "2. (Optional) Configure additional services:"
echo "   - Supabase for cloud sync"
echo "   - Google Maps for map visualizations"
echo "   - Gemini AI for route recommendations"
echo ""
echo "3. See docs/setup/CREDENTIALS_SETUP.md for detailed setup"
echo ""
echo "4. Run 'flutter run' to start the app"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "For help:"
echo "  - SETUP.md for complete setup instructions"
echo "  - CONTRIBUTING.md for development guidelines"
echo "  - GitHub Issues: https://github.com/yourusername/zwiftdataviewer/issues"
echo ""
