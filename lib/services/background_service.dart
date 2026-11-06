import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:geolocator/geolocator.dart';
import 'shake_detection_service.dart';
import 'emergency_trigger_service.dart';
import 'location_tracker_service.dart';

Future<void> initializeBackgroundService() async {
  final service = FlutterBackgroundService();

  await service.configure(
    androidConfiguration: AndroidConfiguration(
      onStart: onStart,
      autoStart: true,
      isForegroundMode: true,
      notificationChannelId: 'women_safety_channel',
      initialNotificationTitle: 'Women Safety App',
      initialNotificationContent: 'Protecting you in the background',
      foregroundServiceNotificationId: 888,
    ),
    iosConfiguration: IosConfiguration(
      autoStart: true,
      onForeground: onStart,
      onBackground: onIosBackground,
    ),
  );

  // Note: Need to start the service manually if we want to wait for permissions in UI first.
  // We've set autoStart to true, but typically it starts immediately.
}

@pragma('vm:entry-point')
Future<bool> onIosBackground(ServiceInstance service) async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();
  return true;
}

@pragma('vm:entry-point')
void onStart(ServiceInstance service) async {
  DartPluginRegistrant.ensureInitialized();
  WidgetsFlutterBinding.ensureInitialized();

  if (service is AndroidServiceInstance) {
    service.on('setAsForeground').listen((event) {
      service.setAsForegroundService();
    });

    service.on('setAsBackground').listen((event) {
      service.setAsBackgroundService();
    });

    service.on('stopService').listen((event) {
      service.stopSelf();
    });
  }

  // 1. Initialize Shake Detection in Background
  final shakeService = ShakeDetectionService(
    onShakeDetected: () {
      debugPrint("Shake detected in background! Triggering SOS.");
      EmergencyTriggerService.triggerEmergency();
      // Optional: use flutter_local_notifications to alert the user it was triggered
    },
  );
  shakeService.start();

  // 2. Initialize Location Tracker Polling
  final locationTracker = LocationTrackerService();

  Timer.periodic(const Duration(seconds: 15), (timer) async {
    // Only check location if tracking is active
    if (service is AndroidServiceInstance) {
      if (await service.isForegroundService()) {
        service.setForegroundNotificationInfo(
          title: "Women Safety App",
          content: "Active & Monitoring",
        );
      }
    }

    try {
      if (locationTracker.isTracking) {
        Position position = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
          ),
        );
        // locationTracker will internally check if destination is set and track it
        await locationTracker.checkLocation(position);
      }
    } catch (e) {
      debugPrint("Background location error: $e");
    }
  });
}
