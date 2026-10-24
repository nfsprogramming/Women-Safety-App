# Contributing to Women Safety App

Thank you for your interest in contributing to the **Women Safety App**! We welcome contributions that improve safety, reliability, accessibility, and platform support.

---

## Code of Conduct

Please treat everyone with respect, kindness, and professionalism. We are committed to providing a welcoming and harassment-free environment for all contributors.

---

## How to Contribute

### 1. Reporting Bugs
- Check existing issues before opening a new report.
- Include device model, OS version, Flutter SDK version, reproduction steps, and relevant log outputs.

### 2. Suggesting Enhancements
- Clearly explain the problem the enhancement solves and why it benefits user safety.
- Keep battery efficiency and background execution limits in mind when proposing features.

### 3. Pull Requests
1. Fork the repository and create a feature branch (`git checkout -b feature/amazing-feature`).
2. Follow the existing architecture and Flutter/Dart best practices.
3. Ensure all tests and static analysis pass:
   ```bash
   flutter analyze
   flutter test
   ```
4. Format your code cleanly:
   ```bash
   dart format .
   ```
5. Commit your changes with clear, descriptive commit messages.
6. Submit a Pull Request targeting the `main` branch.

---

## Development Setup

1. Install [Flutter SDK](https://docs.flutter.dev/get-started/install) (>= 3.10.7) and Android Studio / VS Code.
2. Clone your fork and fetch dependencies:
   ```bash
   flutter pub get
   ```
3. Run the app on an Android device or emulator:
   ```bash
   flutter run
   ```

---

## Security Vulnerability Reporting

If you discover a security vulnerability or critical issue affecting emergency SOS dispatch, please contact the maintainers directly or use GitHub's private vulnerability reporting feature rather than opening a public issue.
