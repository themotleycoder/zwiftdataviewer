# Security Policy

## Reporting a Vulnerability

If you discover a security vulnerability in Zwift Data Viewer, please report it privately.

**DO NOT create a public GitHub issue for security vulnerabilities.**

### How to Report

1. Email security concerns to: [your-email@example.com]
2. Include a description of the vulnerability
3. Provide steps to reproduce if applicable
4. Suggest a fix if you have one

You should receive a response within 48 hours acknowledging your report.

## Security Best Practices

### Credential Management

This application requires several API credentials to function:

- **Strava API credentials** (required for core functionality)
- **Supabase credentials** (optional, for cloud sync)
- **Google Maps API key** (optional, for map features)
- **Gemini AI key** (optional, for AI recommendations)

### Protecting Your Credentials

1. **NEVER commit `lib/secrets.dart` to version control**
   - This file is in `.gitignore` by default
   - Always use the template files (`.example` suffix)

2. **Restrict API keys appropriately**
   - **Google Maps**: Restrict by package name/bundle ID
     - Android: `com.motleycoder.zwiftdataviewer`
     - iOS: Your Bundle ID
   - **Strava**: Use HTTPS redirect URIs only
   - **Supabase**: Implement Row Level Security (RLS)

3. **Rotate compromised credentials immediately**
   - If you accidentally commit credentials, rotate them
   - GitHub secret scanning may alert you automatically

4. **Use environment variables for CI/CD**
   - Never hardcode credentials in CI/CD configs
   - Use encrypted secrets in GitHub Actions

### API Key Restrictions

#### Google Maps API Key
```
Application restrictions:
- Android apps: com.motleycoder.zwiftdataviewer
- iOS apps: [Your Bundle ID]

API restrictions:
- Maps SDK for Android
- Maps SDK for iOS
```

#### Strava API
```
Authorization Callback Domain:
- localhost (for development)
- your-domain.com (for production)
```

### Data Storage

- **Local SQLite database**: Unencrypted, stores activity data locally
- **SharedPreferences**: Stores authentication tokens (OS-protected)
- **Supabase**: Cloud storage with Row Level Security

### Network Security

- All API communication uses HTTPS
- Strava OAuth tokens refreshed automatically
- No sensitive data logged in production builds

## Supported Versions

| Version | Supported          |
| ------- | ------------------ |
| 1.x.x   | :white_check_mark: |
| < 1.0   | :x:                |

## Security Updates

Security updates will be released as patch versions and announced via:
- GitHub Security Advisories
- Release notes
- Repository discussions

## Dependencies

This project uses several third-party dependencies. Security advisories for dependencies are monitored via:
- GitHub Dependabot
- `flutter pub outdated`

Regular dependency updates are performed to address security vulnerabilities.

## Known Security Considerations

1. **Local Data Storage**: Activity data is stored unencrypted locally. Users should be aware that anyone with device access can read this data.

2. **Token Storage**: OAuth tokens are stored in platform-specific secure storage (Keychain on iOS, EncryptedSharedPreferences on Android).

3. **Supabase RLS**: If using Supabase, ensure Row Level Security policies are properly configured (see docs/setup/supabase-setup.md).

## Responsible Disclosure

We follow responsible disclosure practices:
- Security issues are fixed before public disclosure
- Credits given to security researchers (if desired)
- Timeline: 90 days from report to public disclosure
