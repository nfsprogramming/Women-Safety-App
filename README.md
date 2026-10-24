# Women Safety App (`women_safety_flutter`)

[![Flutter](https://img.shields.io/badge/Flutter-3.10%2B-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.0%2B-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20iOS%20%7C%20Cross--Platform-3DDC84?logo=android&logoColor=white)](https://flutter.dev/multi-platform)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![CI Status](https://img.shields.io/badge/CI-Passing-brightgreen.svg)](#continuous-integration--releases)

A cross-platform mobile safety application engineered with Flutter and native Android background services. Designed to safeguard individuals in distress situations through high-speed SOS alerting, multiple hardware & gesture triggers, real-time GPS location broadcasting, and automated safe route deviation tracking.

---

## Table of Contents

- [Overview & Problem Solved](#overview--problem-solved)
- [Key Features](#key-features)
- [Architecture & Tech Stack](#architecture--tech-stack)
- [Project Structure](#project-structure)
- [Prerequisites & Permissions](#prerequisites--permissions)
- [Getting Started](#getting-started)
- [Development & Quality Commands](#development--quality-commands)
- [Building & Packaging for Release](#building--packaging-for-release)
- [Continuous Integration & Releases](#continuous-integration--releases)
- [Privacy & Security](#privacy--security)
- [Contributing](#contributing)
- [License](#license)
- [Maintainers](#maintainers)

---

## Overview & Problem Solved

In high-risk or emergency situations, individuals often lack the time or physical ability to unlock a smartphone, navigate through complex menus, or compose a distress message. 

The **Women Safety App** solves this problem through immediate, multi-channel distress triggers that operate even when the screen is locked, the application is in the background, or network connectivity is limited. It transmits live GPS coordinates directly to trusted emergency contacts via SMS with zero reliance on external proprietary servers.

---

## Key Features

- **Instant SOS Trigger (Press & Hold):** Large, prominent dashboard button with tactile pressure confirmation to prevent accidental misfires while enabling rapid dispatch.
- **Accurate Live Location Broadcasting:** Interrogates on-device GPS hardware to retrieve coordinates with high accuracy and appends a clickable Google Maps navigation link.
- **Automated Multi-Contact SMS Dispatch:** Dispatches emergency distress messages across all stored emergency contacts simultaneously using native Android `SmsBroadcastReceiver`.
- **Triple-Shake Gesture Detection:** Accelerometer-powered gesture detection (`sensors_plus`) that monitors movement patterns in the foreground and background to trigger SOS upon 3 rapid shakes.
- **Hardware Volume Button Trigger:** Native Android `AccessibilityService` (`VolumeAccessibilityService`) capable of capturing triple volume-button presses within 2 seconds even when the device is locked.
- **Safe Route Deviation Monitoring:** Allows users to pin a target destination on the map. The background service polls location every 15 seconds, automatically alerting emergency contacts if the user deviates by more than 500 meters from the planned route.
- **Safe Arrival Confirmation:** Automatically detects arrival within 50 meters of the destination, dispatches an arrival confirmation SMS, and powers down active tracking.
- **Offline-Capable Interactive Map:** OpenStreetMap integration via Leaflet and `flutter_map` with interactive custom markers and position tracking.
- **Local-First Privacy Architecture:** Contact lists, tracking state, and preferences reside solely on the physical device in encrypted storage (`SharedPreferences`).

---

## Architecture & Tech Stack

### Core Technologies
- **Framework:** [Flutter](https://flutter.dev) (Dart SDK `^3.10.7`)
- **State & UI Architecture:** Material 3 UI shell with `IndexedStack` persistent bottom navigation.
- **Native Android Layer:** Kotlin (`SmsBroadcastReceiver`, `VolumeAccessibilityService`, Android Foreground Service).
- **Mapping & Geo-spatial:** `flutter_map`, `latlong2`, OpenStreetMap tile servers.
- **Hardware Integration:** `geolocator`, `sensors_plus`, `flutter_background_service`, `permission_handler`, `android_intent_plus`.
- **Local Persistence:** `shared_preferences` with JSON encoding.

---

## Project Structure

```text
women_safety_flutter/
├── android/
│   ├── app/
│   │   ├── build.gradle.kts           # Android application configuration
│   │   └── src/main/
│   │       ├── AndroidManifest.xml    # Native permissions & service declarations
│   │       ├── kotlin/.../
│   │       │   ├── MainActivity.kt                # Flutter activity wrapper
│   │       │   ├── SmsBroadcastReceiver.kt        # Native SMS dispatch receiver
│   │       │   └── VolumeAccessibilityService.kt  # Hardware button listener
│   │       └── res/xml/
│   │           └── accessibility_service_config.xml
│   └── build.gradle.kts
├── lib/
│   ├── main.dart                      # App entry point & navigation shell
│   ├── screens/
│   │   ├── main_screen.dart           # Dashboard with SOS button & shake toggle
│   │   ├── contacts_screen.dart       # Emergency contacts management
│   │   ├── map_screen.dart            # Map view & route tracking destination selector
│   │   └── settings_screen.dart       # About dialogs & privacy policy
│   └── services/
│       ├── background_service.dart    # Background service initialization & lifecycle
│       ├── emergency_trigger_service.dart # SOS trigger, location retrieval, & broadcast
│       ├── location_tracker_service.dart  # Route tracking & deviation alert engine
│       └── shake_detection_service.dart   # Accelerometer shake math & timeout loop
├── test/
│   └── widget_test.dart               # Dashboard and navigation render tests
├── .github/
│   └── workflows/
│       ├── ci.yml                     # Continuous integration workflow
│       └── release.yml                # Automated GitHub release & APK build workflow
├── docs/
│   └── RELEASE_NOTES_v1.0.0.md        # Detailed v1.0.0 release notes
├── .gitignore                         # Comprehensive ignore rules
├── CONTRIBUTING.md                    # Contribution guidelines
├── LICENSE                            # MIT License
└── pubspec.yaml                       # Application manifest & dependencies
```

---

## Prerequisites & Permissions

### System Requirements
- **Flutter SDK:** `>= 3.10.7`
- **Dart SDK:** `>= 3.0.0`
- **Android SDK:** Compile SDK 34+, Target SDK 34+, Min SDK 21+
- **JDK:** Java 17

### Required Android Permissions
When running on Android devices, the following permissions are requested for safety operations:
- `android.permission.SEND_SMS` — To dispatch emergency SOS text messages.
- `android.permission.ACCESS_FINE_LOCATION` — For precise emergency coordinates.
- `android.permission.ACCESS_BACKGROUND_LOCATION` — To monitor safe routes when the app is in the background.
- `android.permission.FOREGROUND_SERVICE` & `FOREGROUND_SERVICE_LOCATION` — For persistent background monitoring.
- `android.permission.BIND_ACCESSIBILITY_SERVICE` — Optional permission to enable hardware volume-button triggers.

---

## Getting Started

### 1. Clone the Repository
```bash
git clone https://github.com/nfsprogramming/Women-Safety-App.git
cd Women-Safety-App
```

### 2. Install Dependencies
```bash
flutter pub get
```

### 3. Run on a Connected Device
```bash
flutter run
```

---

## Development & Quality Commands

### Static Code Analysis
Run Flutter's static analyzer to ensure zero lints and warnings:
```bash
flutter analyze
```

### Run Automated Tests
Execute unit and widget test suites:
```bash
flutter test
```

### Code Formatting
Ensure adherence to standard Dart style conventions:
```bash
dart format --set-exit-if-changed .
```

---

## Building & Packaging for Release

### 1. Build Android APK (Direct Sideloading)
Generates a standalone, installable release APK:
```bash
flutter build apk --release
```
*Output location:* `build/app/outputs/flutter-apk/app-release.apk`

### 2. Build Android App Bundle (AAB for Google Play)
Generates the optimized publishing bundle:
```bash
flutter build appbundle --release
```
*Output location:* `build/app/outputs/bundle/release/app-release.aab`

---

## Continuous Integration & Releases

Automated workflows are configured using GitHub Actions:

- **CI Pipeline (`.github/workflows/ci.yml`):** Runs on every push and pull request to `main`, validating formatting, static analysis, unit tests, and debug compilation.
- **Release Automation (`.github/workflows/release.yml`):** Triggers automatically on version tags (e.g., `v1.0.0`), builds release APK and AAB binaries, computes SHA-256 checksums, and publishes a new GitHub Release with attached assets.

---

## Privacy & Security

- **Zero Cloud Storage:** All emergency contacts, phone numbers, and route tracking parameters are stored locally on the device using Android's private `SharedPreferences`.
- **Zero Third-Party Telemetry:** No user analytics or tracking libraries are bundled.
- **SMS Transparency:** SMS messages are sent only upon intentional user interaction (SOS button, triple-shake, hardware button press, or confirmed route deviation).

---

## Contributing

Contributions are welcome! Please review [CONTRIBUTING.md](CONTRIBUTING.md) for guidelines on code standards, testing, and pull requests.

---

## License

This project is licensed under the **MIT License**. See the [LICENSE](LICENSE) file for complete details.

---

## Maintainers

- **Author & Maintainer:** [nfsprogramming](https://github.com/nfsprogramming)  
- **Contact:** mohammed.nifras.000555@gmail.com
