# Women Safety App (`women_safety_flutter`)

[![Flutter](https://img.shields.io/badge/Flutter-3.10%2B-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.0%2B-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20iOS%20%7C%20Cross--Platform-3DDC84?logo=android&logoColor=white)](https://flutter.dev/multi-platform)
[![CI](https://github.com/nfsprogramming/Women-Safety-App/actions/workflows/ci.yml/badge.svg)](https://github.com/nfsprogramming/Women-Safety-App/actions/workflows/ci.yml)
[![Release](https://img.shields.io/github/v/release/nfsprogramming/Women-Safety-App)](https://github.com/nfsprogramming/Women-Safety-App/releases)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

A cross-platform mobile safety application engineered with Flutter and native Android background services. Designed to safeguard individuals in distress situations through high-speed SOS alerting, multiple hardware & gesture triggers, real-time GPS location broadcasting, and automated safe route deviation tracking.

---

## Table of Contents

- [Overview & Problem Solved](#overview--problem-solved)
- [Key Features](#key-features)
- [Architecture & Tech Stack](#architecture--tech-stack)
- [Project Structure](#project-structure)
- [Prerequisites & Permissions](#prerequisites--permissions)
- [Installation & Setup](#installation--setup)
- [Configuration & Usage](#configuration--usage)
- [Known Limitations](#known-limitations)
- [Development & Quality Commands](#development--quality-commands)
- [Building & Releases](#building--releases)
- [Privacy & Security](#privacy--security)
- [Contributing](#contributing)
- [License](#license)
- [Maintainers](#maintainers)

---

## Overview & Problem Solved

In high-risk or emergency situations, individuals often lack the time or physical ability to unlock a smartphone, navigate through complex menus, or compose a distress message. 

The **Women Safety App** addresses this challenge through immediate, multi-channel distress triggers that operate even when the screen is locked, the application is in the background, or network connectivity is limited. It transmits live GPS coordinates directly to trusted emergency contacts via SMS with zero reliance on external proprietary servers.

---

## Key Features

- **Instant SOS Trigger (Press & Hold):** Prominent dashboard button with tactile long-press confirmation to prevent accidental misfires while enabling rapid emergency dispatch.
- **Accurate Live Location Broadcasting:** Interrogates on-device GPS hardware (`geolocator`) to retrieve coordinates with high accuracy and appends a clickable Google Maps navigation link.
- **Automated Multi-Contact SMS Dispatch:** Dispatches emergency distress messages across all stored emergency contacts simultaneously using native Android `SmsBroadcastReceiver`.
- **Triple-Shake Gesture Detection:** Accelerometer-powered gesture detection (`sensors_plus`) that monitors movement patterns in foreground and background loops to trigger SOS upon 3 rapid shakes within 3 seconds.
- **Hardware Volume Button Trigger:** Native Android `AccessibilityService` (`VolumeAccessibilityService`) capable of capturing triple volume-button presses within 2 seconds even when the device is locked.
- **Safe Route Deviation Monitoring:** Allows users to select a destination by long-pressing on the interactive map. The background service polls location every 15 seconds, automatically alerting emergency contacts if the user deviates by more than 500 meters from the destination trajectory.
- **Safe Arrival Confirmation:** Automatically detects arrival within 50 meters of the destination, dispatches an arrival confirmation SMS, and stops active tracking.
- **Interactive OpenStreetMap Integration:** Map integration via `flutter_map` and OpenStreetMap tile servers with interactive position tracking and destination markers.
- **Local-First Privacy Architecture:** Contact lists, tracking state, and preferences reside solely on the physical device in `SharedPreferences` with zero cloud telemetry.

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
├── .github/
│   └── workflows/
│       ├── ci.yml                     # Continuous integration workflow
│       └── release.yml                # Automated GitHub release & APK build workflow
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
├── docs/
│   └── RELEASE_NOTES_v1.0.0.md        # Detailed v1.0.0 release notes
├── lib/
│   ├── main.dart                      # App entry point & navigation shell
│   ├── screens/
│   │   ├── contacts_screen.dart       # Emergency contacts management
│   │   ├── main_screen.dart           # Dashboard with SOS button & shake toggle
│   │   ├── map_screen.dart            # Map view & route tracking destination selector
│   │   └── settings_screen.dart       # About dialogs & permissions guidance
│   └── services/
│       ├── background_service.dart    # Background service initialization & lifecycle
│       ├── emergency_trigger_service.dart # SOS trigger, location retrieval, & broadcast
│       ├── location_tracker_service.dart  # Route tracking & deviation alert engine
│       └── shake_detection_service.dart   # Accelerometer shake math & timeout loop
├── test/
│   └── widget_test.dart               # Dashboard and navigation render tests
├── .gitignore                         # Comprehensive ignore rules
├── analysis_options.yaml              # Static analysis and lint rules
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
- `android.permission.SEND_SMS` — To dispatch emergency SOS text messages directly via cellular carrier.
- `android.permission.ACCESS_FINE_LOCATION` — For precise emergency GPS coordinates.
- `android.permission.ACCESS_BACKGROUND_LOCATION` — To monitor safe routes when the app is backgrounded.
- `android.permission.FOREGROUND_SERVICE` & `FOREGROUND_SERVICE_LOCATION` — For persistent background monitoring.
- `android.permission.BIND_ACCESSIBILITY_SERVICE` — To enable hardware volume-button triggers when the phone is locked.

---

## Installation & Setup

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

## Configuration & Usage

1. **Add Emergency Contacts:** Navigate to the **Contacts** tab and add at least one trusted phone number.
2. **Configure Triggers:**
   - **SOS Button:** Long-press the red SOS button on the home screen.
   - **Shake Trigger:** Toggle shake detection on the home screen. Shake the device 3 times quickly.
   - **Hardware Volume Trigger:** Enable the Women Safety Accessibility Service in Android *Settings > Accessibility*. Click either volume button 3 times within 2 seconds.
3. **Safe Route Tracking:** Open the **Map** tab, long-press your intended destination on the map, and tap **Start Tracking**. If your current location deviates by more than 500 meters, an emergency alert is automatically dispatched to your contacts.

---

## Known Limitations

- **Cellular Network Required:** Automated SMS dispatch requires an active SIM card and carrier reception. If offline or in airplane mode, messages cannot be delivered.
- **Android-Specific Background Triggers:** Direct background SMS broadcast and Accessibility Service volume button detection are Android-specific native capabilities. On iOS, SMS dispatch requires manual user confirmation via `MFMessageComposeViewController`.
- **Background Location Battery Usage:** Continuous background location tracking during active safe-route navigation increases battery consumption.
- **Accessibility Service Whitelist:** On Android 13+ devices, restricted settings must be allowed manually for sideloaded applications to enable Accessibility Services.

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
Verify code formatting against standard Dart style rules:
```bash
dart format --output=none --set-exit-if-changed .
```

---

## Building & Releases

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

### Download Pre-built Releases
Pre-compiled APK and AAB binaries are published on the [GitHub Releases page](https://github.com/nfsprogramming/Women-Safety-App/releases).

---

## Privacy & Security

- **Zero Cloud Storage:** All emergency contacts, phone numbers, and route tracking parameters are stored locally on the device using private `SharedPreferences`.
- **Zero Third-Party Telemetry:** No user analytics, crash reporters, or tracking libraries are bundled.
- **SMS Transparency:** SMS messages are sent only upon intentional user interaction (SOS button long-press, triple-shake, hardware button press, or confirmed route deviation).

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
