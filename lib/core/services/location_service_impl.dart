import 'dart:async';
import 'package:geolocator/geolocator.dart';
import 'location_service.dart';

class LocationServiceImpl implements LocationService {
  StreamSubscription<Position>? _positionStreamSubscription;
  final _locationStreamController = StreamController<LocationData>.broadcast();
  bool _isTracking = false;

  @override
  bool get isTracking => _isTracking;

  @override
  Stream<LocationData> get locationStream => _locationStreamController.stream;

  @override
  Future<LocationData?> getCurrentLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw Exception('Location services are disabled.');
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw Exception('Location permissions are denied.');
        }
      }

      if (permission == LocationPermission.deniedForever) {
        throw Exception('Location permissions are permanently denied, we cannot request permissions.');
      }

      Position position = await Geolocator.getCurrentPosition();
      return _mapPositionToLocationData(position);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<void> startTracking() async {
    if (_isTracking) return;

    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('Location services are disabled.');
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
       permission = await Geolocator.requestPermission();
       if (permission == LocationPermission.deniedForever) {
         throw Exception('Location permissions are permanently denied, we cannot request permissions.');
       }
       if (permission != LocationPermission.whileInUse && permission != LocationPermission.always) {
         throw Exception('Location permissions are denied.');
       }
    }

    _isTracking = true;
    _positionStreamSubscription = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 5,
      ),
    ).listen(
      (Position position) {
        _locationStreamController.add(_mapPositionToLocationData(position));
      },
      onError: (e) {
        _isTracking = false;
      },
    );
  }

  @override
  Future<void> stopTracking() async {
    await _positionStreamSubscription?.cancel();
    _positionStreamSubscription = null;
    _isTracking = false;
  }

  LocationData _mapPositionToLocationData(Position position) {
    return LocationData(
      latitude: position.latitude,
      longitude: position.longitude,
      accuracy: position.accuracy,
      timestamp: position.timestamp,
    );
  }
}
