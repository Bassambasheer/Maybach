import 'dart:async';

class LocationData {
  final double latitude;
  final double longitude;
  final double accuracy;
  final DateTime timestamp;
  
  const LocationData({
    required this.latitude,
    required this.longitude,
    required this.accuracy,
    required this.timestamp,
  });
}

abstract class LocationService {
  Future<void> startTracking();
  Future<void> stopTracking();
  Stream<LocationData> get locationStream;
  Future<LocationData?> getCurrentLocation();
  bool get isTracking;
}
