# Zwift Data Viewer

A comprehensive Flutter application for analyzing and visualizing Zwift cycling activities through Strava integration.

[![MIT License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)
[![Flutter](https://img.shields.io/badge/Flutter-3.0%2B-blue.svg)](https://flutter.dev/)
[![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20iOS-lightgrey.svg)](https://flutter.dev/)

## ✨ Features

- **Strava Integration** - Seamless OAuth authentication and activity sync
- **Activity Analysis** - Detailed metrics including power, heart rate, elevation
- **Route Tracking** - Browse Zwift routes with climb information
- **AI Recommendations** - Intelligent route suggestions powered by Google Gemini
- **Local Storage** - All data stored locally in SQLite for privacy and offline access
- **Interactive Charts** - Beautiful data visualization with Syncfusion
- **Calendar View** - Track your Zwift events and ride history

## 🚀 Quick Start

### Prerequisites

- Flutter SDK 3.0.0 or higher
- Dart SDK 2.17.0 or higher
- Strava account and API credentials (free - see setup guide)
- Android Studio or Xcode for mobile development

### Installation

1. **Clone the repository**
   ```bash
   git clone --recurse-submodules https://github.com/themotleycoder/zwiftdataviewer.git
   cd zwiftdataviewer
   ```

2. **Run setup script**
   ```bash
   chmod +x scripts/setup.sh
   ./scripts/setup.sh
   ```

3. **Configure API credentials**

   Edit `lib/secrets.dart` with your credentials:
   - **Required**: Strava API credentials (get from https://www.strava.com/settings/api)
   - **Optional**: Google Maps, Gemini AI

   See [docs/setup/CREDENTIALS_SETUP.md](docs/setup/CREDENTIALS_SETUP.md) for detailed instructions.

4. **Run the app**
   ```bash
   flutter run
   ```

For complete setup instructions, see [SETUP.md](SETUP.md).

## 📚 Documentation

- **[Setup Guide](SETUP.md)** - Complete installation and configuration instructions
- **[Credentials Setup](docs/setup/CREDENTIALS_SETUP.md)** - Step-by-step API key configuration
- **[Architecture Overview](docs/architecture.md)** - System design and patterns
- **[Contributing Guide](CONTRIBUTING.md)** - How to contribute to the project
- **[Security Policy](SECURITY.md)** - Security best practices and reporting

## 🏗️ Architecture

**Technology Stack**:
- Flutter + Dart with Riverpod state management
- Data layer: Strava API → SQLite (local storage only)
- Offline-first architecture with local data persistence

**Key Components**:
- [lib/utils/repository/hybrid_activities_repository.dart](lib/utils/repository/hybrid_activities_repository.dart) - Central data access layer
- [lib/providers/activities_provider.dart](lib/providers/activities_provider.dart) - State management
- [lib/services/route_recommendation_service.dart](lib/services/route_recommendation_service.dart) - AI route recommendations

For detailed architecture documentation, see [docs/architecture.md](docs/architecture.md).

## 🔧 Configuration

### Required
- **Strava API** - Core functionality for activity sync

### Optional Features
- **Google Maps** - Route visualization
- **Gemini AI** - Intelligent route recommendations (see [AI guide](docs/features/ai-integration.md))

## 🏗️ Building

### Development Build
```bash
flutter run
```

### Production Build

**Android:**
```bash
flutter build apk --release
# or for Play Store
flutter build appbundle --release
```

**iOS:**
```bash
flutter build ios --release
# or for App Store
flutter build ipa --release
```

See documentation for signing configuration.

## 🤝 Contributing

Contributions are welcome! Please read [CONTRIBUTING.md](CONTRIBUTING.md) for guidelines.

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🔒 Security

Security is important to us. See [SECURITY.md](SECURITY.md) for our security policy and how to report vulnerabilities.

## 🙏 Acknowledgments

- **Strava API** for activity data
- **Zwift** for the virtual cycling platform
- **Flutter** and **Dart** teams
- All contributors and testers

## 📞 Support

- **Issues**: [GitHub Issues](https://github.com/themotleycoder/zwiftdataviewer/issues)
- **Discussions**: [GitHub Discussions](https://github.com/themotleycoder/zwiftdataviewer/discussions)

---

**Powered by Strava** 🚴‍♂️

Made with ❤️ for the Zwift community
