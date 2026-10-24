import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import '../services/emergency_trigger_service.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  bool _isShakeDetectionActive = true;

  @override
  void initState() {
    super.initState();
    _requestPermissions();
    _checkServiceStatus();
  }

  Future<void> _checkServiceStatus() async {
    try {
      final isRunning = await FlutterBackgroundService().isRunning();
      if (mounted) {
        setState(() {
          _isShakeDetectionActive = isRunning;
        });
      }
    } catch (_) {
      // Graceful fallback for tests and platforms without background service
    }
  }

  Future<void> _requestPermissions() async {
    try {
      await [
        Permission.sms,
        Permission.location,
        Permission.locationAlways,
        Permission.camera,
        Permission.phone,
      ].request();
    } catch (_) {
      // Graceful fallback in test or restricted environments
    }
  }

  void _toggleShakeDetection(bool value) async {
    try {
      final service = FlutterBackgroundService();
      var isRunning = await service.isRunning();

      if (value) {
        if (!isRunning) {
          service.startService();
        }
      } else {
        if (isRunning) {
          service.invoke("stopService");
        }
      }
    } catch (_) {
      // Ignored on unsupported platforms or during tests
    }

    setState(() {
      _isShakeDetectionActive = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Dashboard',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Spacer(),
            // Big SOS Button
            GestureDetector(
              onLongPress: () async {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Sending SOS Alerts...')),
                );
                await EmergencyTriggerService.triggerEmergency();
              },
              child: Container(
                width: 250,
                height: 250,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.red.shade600,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.red.shade200,
                      blurRadius: 40,
                      spreadRadius: 10,
                    ),
                  ],
                ),
                child: const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.warning_amber_rounded,
                        size: 80,
                        color: Colors.white,
                      ),
                      SizedBox(height: 10),
                      Text(
                        'SOS',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 4,
                        ),
                      ),
                      Text(
                        'Press & Hold',
                        style: TextStyle(color: Colors.white70, fontSize: 16),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const Spacer(),
            // Settings Card
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 24.0,
                vertical: 20.0,
              ),
              child: Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      SwitchListTile(
                        title: const Text(
                          'Shake Detection',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: const Text(
                          'Trigger SOS by shaking phone 3 times',
                        ),
                        value: _isShakeDetectionActive,
                        onChanged: _toggleShakeDetection,
                        activeTrackColor: theme.colorScheme.primary,
                        secondary: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primaryContainer,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            Icons.vibration,
                            color: theme.colorScheme.onPrimaryContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
