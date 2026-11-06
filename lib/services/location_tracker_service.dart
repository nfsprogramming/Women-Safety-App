import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:android_intent_plus/android_intent.dart';
import 'dart:io' show Platform;

class LocationTrackerService {
  static const double maxDeviationMeters = 500.0;
  static const double arrivalThresholdMeters = 50.0;

  bool _isTracking = false;

  bool get isTracking => _isTracking;

  Future<void> startTracking(Position destination) async {
    _isTracking = true;
    await _saveDestination(destination);
    debugPrint("Started tracking to destination");
  }

  Future<void> stopTracking() async {
    _isTracking = false;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove("tracking_destination");
    debugPrint("Stopped tracking");
  }

  Future<void> checkLocation(Position currentLocation) async {
    if (!_isTracking) return;

    final destination = await _getDestination();
    if (destination == null) return;

    double distanceToDestination = Geolocator.distanceBetween(
      currentLocation.latitude,
      currentLocation.longitude,
      destination.latitude,
      destination.longitude,
    );

    if (distanceToDestination > maxDeviationMeters) {
      await _sendDeviationAlert(currentLocation, distanceToDestination);
    }

    if (distanceToDestination < arrivalThresholdMeters) {
      await _sendArrivalConfirmation(currentLocation);
      await stopTracking();
    }
  }

  Future<void> _sendDeviationAlert(Position location, double deviation) async {
    final prefs = await SharedPreferences.getInstance();
    final contactsJson = prefs.getString("emergency_contacts") ?? "[]";

    try {
      List<dynamic> parsedList = jsonDecode(contactsJson);
      List<String> phoneNumbers = parsedList
          .map((contact) => contact['phone'] as String)
          .toList();

      if (phoneNumbers.isEmpty) return;

      String message =
          '''
⚠️ ROUTE DEVIATION ALERT

Your contact has deviated from their planned route.

Current Location:
https://maps.google.com/?q=${location.latitude},${location.longitude}

Deviation: ${deviation.toInt()}m from planned route''';

      if (Platform.isAndroid) {
        AndroidIntent intent = AndroidIntent(
          action: 'com.example.women_safety.SEND_SOS',
          package: 'com.example.women_safety_flutter',
          componentName:
              'com.example.women_safety_flutter.SmsBroadcastReceiver',
          arguments: <String, dynamic>{'message': message},
        );
        await intent.sendBroadcast();
      }

      // Simple throttle could be added here using shared preferences
    } catch (e) {
      debugPrint("Error sending deviation alert: $e");
    }
  }

  Future<void> _sendArrivalConfirmation(Position location) async {
    final prefs = await SharedPreferences.getInstance();
    final contactsJson = prefs.getString("emergency_contacts") ?? "[]";

    try {
      List<dynamic> parsedList = jsonDecode(contactsJson);
      List<String> phoneNumbers = parsedList
          .map((contact) => contact['phone'] as String)
          .toList();

      if (phoneNumbers.isEmpty) return;

      String message = '''
✓ SAFE ARRIVAL

Your contact has safely reached their destination.

Location:
https://maps.google.com/?q=${location.latitude},${location.longitude}''';

      if (Platform.isAndroid) {
        AndroidIntent intent = AndroidIntent(
          action: 'com.example.women_safety.SEND_SOS',
          package: 'com.example.women_safety_flutter',
          componentName:
              'com.example.women_safety_flutter.SmsBroadcastReceiver',
          arguments: <String, dynamic>{'message': message},
        );
        await intent.sendBroadcast();
      }
    } catch (e) {
      debugPrint("Error sending arrival confirmation: $e");
    }
  }

  Future<void> _saveDestination(Position destination) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = jsonEncode({
      "latitude": destination.latitude,
      "longitude": destination.longitude,
    });
    await prefs.setString("tracking_destination", jsonString);
  }

  Future<Position?> _getDestination() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString("tracking_destination");
    if (jsonString == null) return null;

    try {
      final Map<String, dynamic> data = jsonDecode(jsonString);
      return Position(
        latitude: data["latitude"],
        longitude: data["longitude"],
        timestamp: DateTime.now(),
        accuracy: 0.0,
        altitude: 0.0,
        heading: 0.0,
        speed: 0.0,
        speedAccuracy: 0.0,
        altitudeAccuracy: 0.0,
        headingAccuracy: 0.0,
      );
    } catch (e) {
      return null;
    }
  }
}
