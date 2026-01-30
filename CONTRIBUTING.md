# Contributing to Zwift Data Viewer

Thank you for your interest in contributing to Zwift Data Viewer! This document provides guidelines and instructions for contributing.

## Table of Contents
- [Code of Conduct](#code-of-conduct)
- [Getting Started](#getting-started)
- [Development Workflow](#development-workflow)
- [Code Style](#code-style)
- [Testing](#testing)
- [Submitting Changes](#submitting-changes)
- [Reporting Issues](#reporting-issues)

## Code of Conduct

This project adheres to a code of conduct that all contributors are expected to follow:
- Be respectful and inclusive
- Assume good intentions
- Provide constructive feedback
- Focus on the code, not the person

## Getting Started

### Prerequisites

1. Complete the setup in [SETUP.md](SETUP.md)
2. Have a working development environment
3. Familiarity with:
   - Flutter and Dart
   - Git and GitHub workflow
   - Riverpod state management (for this project)

### Development Environment Setup

```bash
# Fork the repository on GitHub

# Clone your fork
git clone --recurse-submodules https://github.com/YOUR_USERNAME/zwiftdataviewer.git
cd zwiftdataviewer

# Add upstream remote
git remote add upstream https://github.com/ORIGINAL_OWNER/zwiftdataviewer.git

# Install dependencies
flutter pub get

# Verify setup
flutter analyze
flutter test
```

## Development Workflow

### 1. Create a Branch

```bash
# Update your main branch
git checkout main
git pull upstream main

# Create a feature branch
git checkout -b feature/your-feature-name
# or
git checkout -b fix/issue-description
```

Branch naming conventions:
- `feature/` - New features
- `fix/` - Bug fixes
- `docs/` - Documentation changes
- `refactor/` - Code refactoring
- `test/` - Test additions or modifications

### 2. Make Changes

- Write clear, concise code
- Follow the code style guidelines below
- Add tests for new functionality
- Update documentation as needed
- Keep commits focused and atomic

### 3. Commit Changes

```bash
git add .
git commit -m "Brief description of changes"
```

**Commit Message Format:**
```
<type>: <short summary>

<optional detailed description>

<optional footer>
```

Types:
- `feat`: New feature
- `fix`: Bug fix
- `docs`: Documentation changes
- `style`: Code style changes (formatting, no logic change)
- `refactor`: Code refactoring
- `test`: Adding or updating tests
- `chore`: Maintenance tasks

Example:
```
feat: Add climb analysis screen

- Implement climb detection algorithm
- Add UI for climb statistics
- Integrate with existing activity data

Closes #123
```

### 4. Push Changes

```bash
git push origin feature/your-feature-name
```

### 5. Create Pull Request

1. Go to GitHub and create a Pull Request
2. Fill out the PR template completely
3. Link related issues
4. Wait for review

## Code Style

### Dart/Flutter Style

This project follows the official [Dart Style Guide](https://dart.dev/guides/language/effective-dart/style).

**Key points:**
- Use `dart format` before committing
- Follow Flutter widget naming conventions
- Prefer `const` constructors where possible
- Use meaningful variable and function names
- Keep functions small and focused

### Code Formatting

```bash
# Format all Dart files
dart format .

# Check formatting without modifying files
dart format --set-exit-if-changed .
```

### Linting

This project uses `flutter_lints`. Run before committing:

```bash
flutter analyze
```

Fix all errors. Warnings should be minimized.

### Project-Specific Conventions

1. **State Management**: Use Riverpod providers
   - Keep providers in `lib/providers/`
   - Document provider purpose with comments

2. **File Organization**:
   ```
   lib/
   ├── config/          # App configuration
   ├── models/          # Data models
   ├── providers/       # Riverpod providers
   ├── screens/         # UI screens
   ├── services/        # Business logic services
   ├── utils/           # Utilities and helpers
   └── widgets/         # Reusable widgets
   ```

3. **Import Order**:
   ```dart
   // Dart imports
   import 'dart:async';

   // Flutter imports
   import 'package:flutter/material.dart';

   // Package imports
   import 'package:riverpod/riverpod.dart';

   // Local imports
   import 'package:zwiftdataviewer/models/activity.dart';
   ```

4. **Documentation**:
   - Add doc comments (`///`) for public APIs
   - Include examples for complex functions
   - Document non-obvious logic with inline comments

## Testing

### Running Tests

```bash
# Run all tests
flutter test

# Run specific test file
flutter test test/models/activity_test.dart

# Run with coverage
flutter test --coverage
```

### Writing Tests

- Add tests for new features
- Update tests when changing existing code
- Aim for good coverage of critical paths
- Use descriptive test names

Test file structure:
```dart
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Feature name', () {
    test('should do something specific', () {
      // Arrange
      final input = 'test data';

      // Act
      final result = functionToTest(input);

      // Assert
      expect(result, expectedValue);
    });
  });
}
```

## Submitting Changes

### Pull Request Checklist

Before submitting a PR, ensure:

- [ ] Code follows style guidelines
- [ ] All tests pass
- [ ] New tests added for new features
- [ ] Documentation updated
- [ ] Commit messages are clear
- [ ] PR description explains changes
- [ ] No merge conflicts with main branch
- [ ] No sensitive data (API keys, passwords) included

### Pull Request Process

1. **Create PR** with clear title and description
2. **Fill out PR template** completely
3. **Link related issues** using keywords (Fixes #123, Closes #456)
4. **Wait for review** - maintainers will review within a few days
5. **Address feedback** - make requested changes
6. **Approval** - once approved, maintainers will merge

### After Your PR is Merged

```bash
# Update your local repository
git checkout main
git pull upstream main

# Delete your feature branch (optional)
git branch -d feature/your-feature-name
git push origin --delete feature/your-feature-name
```

## Reporting Issues

### Before Creating an Issue

1. **Search existing issues** to avoid duplicates
2. **Check documentation** for solutions
3. **Try latest version** - issue may be fixed
4. **Gather information**:
   - Flutter version (`flutter --version`)
   - Device/OS information
   - Steps to reproduce
   - Expected vs actual behavior
   - Screenshots if applicable

### Creating an Issue

Use the appropriate issue template:
- **Bug Report**: For bugs and errors
- **Feature Request**: For new features or enhancements
- **Question**: For general questions

Provide as much detail as possible to help us understand and address the issue.

## Development Tips

### Hot Reload

Use hot reload during development for faster iteration:
- Press `r` in terminal to hot reload
- Press `R` to hot restart
- Press `q` to quit

### Debugging

```bash
# Run in debug mode with verbose logging
flutter run -v

# Use Dart DevTools
flutter pub global activate devtools
flutter pub global run devtools
```

### Database Changes

If modifying the database schema:
1. Update migration scripts in `lib/utils/database/`
2. Increment database version
3. Test migration from previous versions
4. Document changes

### API Changes

If changing Strava API integration:
1. Test with your own Strava account
2. Be mindful of rate limits (200 requests per 15 min)
3. Handle error cases gracefully
4. Update documentation

## Questions?

- **General Questions**: Use [GitHub Discussions](https://github.com/yourusername/zwiftdataviewer/discussions)
- **Bug Reports**: Use [GitHub Issues](https://github.com/yourusername/zwiftdataviewer/issues)
- **Documentation**: Check [docs/](docs/) folder

## Recognition

Contributors will be acknowledged in:
- GitHub contributors list
- Release notes (for significant contributions)

Thank you for contributing to Zwift Data Viewer! 🚴‍♂️
