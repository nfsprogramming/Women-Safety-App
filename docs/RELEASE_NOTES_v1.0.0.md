# Release Notes — Women Safety App v1.0.0

**Release Tag:** `v1.0.0`  
**Date:** October 2026  
**Status:** Stable Production Release  

---

## Overview

The **Women Safety App** (`women_safety_flutter`) is a high-reliability, offline-capable mobile safety application built with Flutter and native Android services. It provides rapid distress alerting, background movement monitoring, hardware-triggered SOS signals, and privacy-first local storage.

---

## Highlights & Features

### 1. Instant SOS Emergency Alert System
- **Press & Hold SOS Trigger:** Large, prominent visual dashboard button equipped with tactile feedback to prevent accidental clicks while enabling immediate triggering.
- **Accurate GPS Coordinate Capture:** Captures high-accuracy real-time location via `geolocator` and constructs a universal Google Maps navigation link.
- **Automated SMS Dispatch:** Integrates with native Android `SmsBroadcastReceiver` to automatically divide and dispatch multi-part emergency SMS messages to all configured emergency contacts.

### 2. Multi-Mode Emergency Triggers
- **Triple-Shake Detection:** Accelerometer-powered shake detection via `sensors_plus` that works continuously in foreground and background execution loops.
- **Hardware Volume Button Trigger:** Native Android `AccessibilityService` (`VolumeAccessibilityService`) detecting triple volume button clicks within 2 seconds, operable even when the screen is locked or the app is closed.

### 3. Safe Route & Deviation Monitoring
- **Route Tracking:** Allows users to long-press any destination on the map to initialize active route protection.
- **Automatic Deviation Detection:** Background polling continuously measures distance between current coordinates and the destination. Triggers an alert if deviation exceeds 500 meters.
- **Arrival Confirmation:** Automatically notifies emergency contacts upon reaching within 50 meters of the destination and concludes tracking.

### 4. Interactive Offline-Capable Map
- High-performance vector tile rendering powered by OpenStreetMap and Leaflet (`flutter_map`).
- Real-time location centering and interactive destination pin placement.

### 5. Local Privacy Architecture
- Zero cloud database dependency for contact information: all emergency contacts and tracking destinations are securely persisted on-device via encrypted `SharedPreferences`.

---

## Supported Platforms

| Platform | Support Level | Notes |
|:---|:---:|:---|
| **Android** (API 26–34+) | **Full Native Support** | Supports background service, SMS dispatch, volume button trigger, and GPS |
| **iOS** | Supported | Core UI and navigation shell; SMS handled via OS dialog |
| **Desktop & Web** | Supported (UI Shell) | Responsive UI shell and map exploration |

---

## Distribution Artifacts

- `women-safety-app-v1.0.0.apk`: Directly installable Android package for direct sideloading or internal testing.
- `women-safety-app-v1.0.0.aab`: Android App Bundle formatted for Google Play Console publication.
- `checksums.txt`: SHA-256 verification hashes for all released binaries.

---

## Installation & Upgrade

1. Download `women-safety-app-v1.0.0.apk` from the GitHub Release assets.
2. Enable installation from unknown sources on your Android device (if sideloading).
3. Grant the required permissions on first launch:
   - Location (Foreground & Background)
   - SMS
   - Phone
   - Accessibility Service (for Volume Button SOS trigger)
4. Add at least one Emergency Contact in the **Contacts** tab before activating SOS features.
