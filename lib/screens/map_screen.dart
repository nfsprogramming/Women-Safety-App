import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import '../services/location_tracker_service.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _mapController = MapController();
  final LocationTrackerService _trackerService = LocationTrackerService();

  LatLng? _currentPosition;
  LatLng? _destination;
  bool _isTracking = false;

  @override
  void initState() {
    super.initState();
    _isTracking = _trackerService.isTracking;
    _determinePosition();
  }

  Future<void> _determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return;
    }
    if (permission == LocationPermission.deniedForever) return;

    Position position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
    );
    setState(() {
      _currentPosition = LatLng(position.latitude, position.longitude);
    });

    _mapController.move(_currentPosition!, 15.0);
  }

  void _onMapLongPress(TapPosition tapPosition, LatLng point) {
    setState(() {
      _destination = point;
    });
  }

  Future<void> _startTracking() async {
    if (_destination != null) {
      await _trackerService.startTracking(
        Position(
          latitude: _destination!.latitude,
          longitude: _destination!.longitude,
          timestamp: DateTime.now(),
          accuracy: 0,
          altitude: 0,
          heading: 0,
          speed: 0,
          speedAccuracy: 0,
          altitudeAccuracy: 0,
          headingAccuracy: 0,
        ),
      );
      setState(() {
        _isTracking = true;
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Safe Route Tracking Started')),
      );
    }
  }

  Future<void> _stopTracking() async {
    await _trackerService.stopTracking();
    setState(() {
      _isTracking = false;
      _destination = null;
    });
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Safe Route Tracking Stopped')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Offline Capable Map'),
        actions: [
          if (_destination != null)
            IconButton(
              icon: const Icon(Icons.directions_run),
              onPressed: _startTracking,
              tooltip: 'Start Tracking',
            ),
        ],
      ),
      body: _currentPosition == null
          ? const Center(child: CircularProgressIndicator())
          : FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: _currentPosition!,
                initialZoom: 15.0,
                onLongPress: _onMapLongPress,
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.example.women_safety_flutter',
                  tileProvider: NetworkTileProvider(),
                  // Using default NetworkTileProvider for now, which has some built-in caching.
                  // For robust caching, CachedNetworkTileProvider can be implemented via flutter_map_cache.
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: _currentPosition!,
                      width: 40,
                      height: 40,
                      child: const Icon(
                        Icons.my_location,
                        color: Colors.blue,
                        size: 40,
                      ),
                    ),
                    if (_destination != null)
                      Marker(
                        point: _destination!,
                        width: 40,
                        height: 40,
                        child: const Icon(
                          Icons.location_on,
                          color: Colors.red,
                          size: 40,
                        ),
                      ),
                  ],
                ),
              ],
            ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          if (_isTracking)
            FloatingActionButton.extended(
              heroTag: "btnStop",
              onPressed: _stopTracking,
              label: const Text('Stop Tracking'),
              icon: const Icon(Icons.stop),
              backgroundColor: Colors.red,
            ),
          if (_isTracking) const SizedBox(height: 16),
          FloatingActionButton.extended(
            heroTag: "btnLocation",
            onPressed: _determinePosition,
            label: const Text('My Location'),
            icon: const Icon(Icons.my_location),
          ),
        ],
      ),
    );
  }
}
