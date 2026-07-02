import 'dart:async';
import 'dart:math';
import 'location_service.dart';

class MockLocationService implements LocationService {
  final _locationStreamController = StreamController<LocationData>.broadcast();
  Timer? _timer;
  bool _isTracking = false;

  // Base location (e.g., somewhere in a city)
  double _currentLat = 28.6139;
  double _currentLon = 77.2090;

  @override
  bool get isTracking => _isTracking;

  @override
  Stream<LocationData> get locationStream => _locationStreamController.stream;

  @override
  Future<LocationData?> getCurrentLocation() async {
    return LocationData(
      latitude: _currentLat,
      longitude: _currentLon,
      accuracy: 5.0,
      timestamp: DateTime.now(),
    );
  }

  @override
  Future<void> startTracking() async {
    if (_isTracking) return;
    _isTracking = true;

    _timer = Timer.periodic(const Duration(seconds: 10), (timer) {
      // Simulate slight movement
      final random = Random();
      _currentLat += (random.nextDouble() - 0.5) * 0.0001;
      _currentLon += (random.nextDouble() - 0.5) * 0.0001;

      _locationStreamController.add(
        LocationData(
          latitude: _currentLat,
          longitude: _currentLon,
          accuracy: 5.0,
          timestamp: DateTime.now(),
        ),
      );
    });
  }

  @override
  Future<void> stopTracking() async {
    _timer?.cancel();
    _timer = null;
    _isTracking = false;
  }
}
