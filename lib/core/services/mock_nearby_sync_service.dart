import 'dart:async';
import 'dart:math';
import 'package:uuid/uuid.dart';
import 'package:maybach/features/nearby/domain/entities/nearby_user.dart';
import 'package:maybach/features/profile/data/models/user_model.dart';
import 'package:maybach/features/nearby/data/models/connection_request_model.dart';
import 'location_service.dart';
import 'nearby_sync_service.dart';

class MockNearbySyncService implements NearbySyncService {
  bool _isActive = false;
  final _usersStreamController = StreamController<List<NearbyUser>>.broadcast();
  final _requestsStreamController = StreamController<List<ConnectionRequest>>.broadcast();
  
  List<NearbyUser> _mockUsers = [];
  List<ConnectionRequest> _mockRequests = [];
  Timer? _simulationTimer;

  @override
  bool get isActive => _isActive;

  @override
  Stream<List<NearbyUser>> get nearbyUsersStream => _usersStreamController.stream;

  @override
  Stream<List<ConnectionRequest>> get requestsStream => _requestsStreamController.stream;

  @override
  Future<void> goActive(UserModel currentUser, LocationData location) async {
    _isActive = true;
    
    // Generate initial mock users
    final random = Random();
    _mockUsers = [
      NearbyUser(
        id: const Uuid().v4(),
        name: 'Priya Sharma',
        phone: '555-0101',
        gender: 'female',
        distance: 85.0 + random.nextInt(20),
        latitude: location.latitude + 0.0005,
        longitude: location.longitude + 0.0005,
        lastSeen: DateTime.now(),
      ),
      NearbyUser(
        id: const Uuid().v4(),
        name: 'Rahul Verma',
        phone: '555-0102',
        gender: 'male',
        distance: 120.0 + random.nextInt(30),
        latitude: location.latitude - 0.001,
        longitude: location.longitude + 0.001,
        lastSeen: DateTime.now(),
      ),
      NearbyUser(
        id: const Uuid().v4(),
        name: 'Ananya Patel',
        phone: '555-0103',
        gender: 'female',
        distance: 160.0 + random.nextInt(20),
        latitude: location.latitude + 0.0015,
        longitude: location.longitude - 0.0005,
        lastSeen: DateTime.now(),
      ),
      NearbyUser(
        id: const Uuid().v4(),
        name: 'Vikram Singh',
        phone: '555-0104',
        gender: 'male',
        distance: 45.0 + random.nextInt(10),
        latitude: location.latitude - 0.0002,
        longitude: location.longitude - 0.0004,
        lastSeen: DateTime.now(),
      ),
    ];
    
    _usersStreamController.add(_mockUsers);
    _requestsStreamController.add(_mockRequests);

    // Simulate movement
    _simulationTimer?.cancel();
    _simulationTimer = Timer.periodic(const Duration(seconds: 15), (timer) {
      if (!_isActive) return;
      
      _mockUsers = _mockUsers.map((u) {
        final newDistance = (u.distance + (random.nextDouble() * 10 - 5)).clamp(10.0, 250.0);
        return u.copyWith(distance: newDistance, lastSeen: DateTime.now());
      }).toList();
      
      _usersStreamController.add(_mockUsers);
    });
  }

  @override
  Future<void> goOffline() async {
    _isActive = false;
    _simulationTimer?.cancel();
    _mockUsers.clear();
    // Don't clear requests, they might persist
  }

  @override
  Future<void> sendRequest(ConnectionRequest request) async {
    _mockRequests.add(request);
    _requestsStreamController.add(_mockRequests);

    // Auto-accept mock requests to female users after 3 seconds for demo purposes
    final toUser = _mockUsers.firstWhere((u) => u.id == request.toUserId, orElse: () => _mockUsers.first);
    if (toUser.gender == 'female') {
      Future.delayed(const Duration(seconds: 3), () {
        respondToRequest(request.id, 'accepted');
      });
    }
  }

  @override
  Future<void> respondToRequest(String requestId, String status) async {
    final index = _mockRequests.indexWhere((r) => r.id == requestId);
    if (index != -1) {
      _mockRequests[index] = _mockRequests[index].copyWith(status: status);
      _requestsStreamController.add(_mockRequests);
    }
  }
}
