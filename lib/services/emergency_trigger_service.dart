import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:android_intent_plus/android_intent.dart';
import 'package:geolocator/geolocator.dart';
import 'dart:io' show Platform;

class EmergencyTriggerService {
  static Future<void> triggerEmergency() async {
    try {
      debugPrint("🚨 EMERGENCY TRIGGERED 🚨");

      // Get High Accuracy Location
      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      String locationLink =
          "https://maps.google.com/?q=${position.latitude},${position.longitude}";
      String message =
          "🚨 EMERGENCY SOS 🚨\nI am in danger and need help immediately!\n\nMy live location:\n$locationLink";

      // Fetch emergency contacts from SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      final contactsStr = prefs.getString('emergency_contacts') ?? '[]';
      final List<dynamic> contacts = jsonDecode(contactsStr);

      if (contacts.isEmpty) {
        debugPrint("No emergency contacts found!");
        return;
      }

      if (Platform.isAndroid) {
        AndroidIntent intent = AndroidIntent(
          action: 'com.example.women_safety.SEND_SOS',
          package: 'com.example.women_safety_flutter',
          componentName:
              'com.example.women_safety_flutter.SmsBroadcastReceiver',
          arguments: <String, dynamic>{'message': message},
        );
        await intent.sendBroadcast();
        debugPrint("Sent SOS Broadcast Intent");
      }
    } catch (e) {
      debugPrint("Error triggering emergency: $e");
    }
  }
}
