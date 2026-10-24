import 'dart:async';
import 'package:sensors_plus/sensors_plus.dart';

class ShakeDetectionService {
  static const double shakeThreshold = 15.0; // Adjusted for sensors_plus values
  static const int shakeCountThreshold = 3;
  static const Duration shakeTimeout = Duration(seconds: 1);

  int _shakeCount = 0;
  DateTime _lastUpdate = DateTime.now();
  double _lastX = 0;
  double _lastY = 0;
  double _lastZ = 0;

  StreamSubscription<AccelerometerEvent>? _accelerometerSubscription;
  final Function onShakeDetected;

  ShakeDetectionService({required this.onShakeDetected});

  void start() {
    _accelerometerSubscription = accelerometerEventStream().listen((
      AccelerometerEvent event,
    ) {
      final now = DateTime.now();
      final diff = now.difference(_lastUpdate).inMilliseconds;

      if (diff > 100) {
        _lastUpdate = now;

        final double x = event.x;
        final double y = event.y;
        final double z = event.z;

        final double speed =
            ((x + y + z) - (_lastX + _lastY + _lastZ)).abs() / diff * 10000;

        if (speed > 800.0) {
          // Keep matching original logic
          _shakeCount++;

          if (_shakeCount >= shakeCountThreshold) {
            onShakeDetected();
            _shakeCount = 0;
          }

          Timer(shakeTimeout, () {
            if (_shakeCount > 0) {
              _shakeCount--;
            }
          });
        }

        _lastX = x;
        _lastY = y;
        _lastZ = z;
      }
    });
  }

  void stop() {
    _accelerometerSubscription?.cancel();
  }
}
