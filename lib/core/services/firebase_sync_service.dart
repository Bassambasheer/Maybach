import 'dart:async';
import 'package:firebase_database/firebase_database.dart';
import 'package:maybach/features/nearby/domain/entities/nearby_user.dart';
import 'package:maybach/features/profile/data/models/user_model.dart';
import 'package:maybach/features/nearby/data/models/connection_request_model.dart';
import 'distance_calculator.dart';
import 'location_service.dart';
import 'nearby_sync_service.dart';
import 'package:maybach/core/constants/app_constants.dart';

class FirebaseSyncService implements NearbySyncService {
  FirebaseDatabase get _db => FirebaseDatabase.instance;
  bool _isActive = false;
  UserModel? _currentUser;
  LocationData? _lastLocation;
  
  final _usersStreamController = StreamController<List<NearbyUser>>.broadcast();
  final _requestsStreamController = StreamController<List<ConnectionRequest>>.broadcast();
  
  StreamSubscription? _usersSub;
  StreamSubscription? _requestsSub;
  Timer? _heartbeatTimer;

  @override
  bool get isActive => _isActive;

  @override
  Stream<List<NearbyUser>> get nearbyUsersStream => _usersStreamController.stream;

  @override
  Stream<List<ConnectionRequest>> get requestsStream => _requestsStreamController.stream;

  @override
  Future<void> goActive(UserModel currentUser, LocationData location) async {
    _isActive = true;
    _currentUser = currentUser;
    _lastLocation = location;
    
    final userRef = _db.ref('active_users/${currentUser.id}');
    
    // Write current user info to active_users (sanitize to remove nulls on Web)
    await userRef.set(_sanitizeMap({
      'name': currentUser.name,
      'phone': currentUser.phone,
      'gender': currentUser.gender,
      'photoPath': currentUser.photoPath, 
      'instagramId': currentUser.instagramId,
      'latitude': location.latitude,
      'longitude': location.longitude,
      'lastSeen': DateTime.now().millisecondsSinceEpoch,
    }));

    // Remove user when they disconnect
    userRef.onDisconnect().remove();

    // Start heartbeat to update lastSeen
    _heartbeatTimer?.cancel();
    _heartbeatTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (_isActive) {
        userRef.update({
          'lastSeen': DateTime.now().millisecondsSinceEpoch,
          // Could also update location here if we had a continuous stream
        });
      }
    });

    // Listen to all active users to find nearby ones
    _usersSub?.cancel();
    _usersSub = _db.ref('active_users').onValue.listen((event) {
      if (!_isActive) return;
      if (event.snapshot.value == null) {
        _usersStreamController.add([]);
        return;
      }

      final Map<dynamic, dynamic> usersMap = event.snapshot.value as Map<dynamic, dynamic>;
      final List<NearbyUser> nearbyList = [];

      usersMap.forEach((key, value) {
        final userId = key.toString();
        if (userId == currentUser.id) return; // Skip self
        
        final data = value as Map<dynamic, dynamic>;
        final lat = data['latitude'] as double?;
        final lon = data['longitude'] as double?;
        final lastSeenMs = data['lastSeen'] as int? ?? 0;
        
        if (lat != null && lon != null) {
          final distance = DistanceCalculator.calculateDistance(
            location.latitude, location.longitude,
            lat, lon,
          );
          
          if (distance <= AppConstants.discoveryRadiusMeters) {
            nearbyList.add(NearbyUser(
              id: userId,
              name: data['name']?.toString() ?? 'Unknown',
              phone: data['phone']?.toString() ?? '',
              gender: data['gender']?.toString() ?? 'male',
              photoPath: data['photoPath']?.toString(),
              instagramId: data['instagramId']?.toString(),
              distance: distance,
              latitude: lat,
              longitude: lon,
              lastSeen: DateTime.fromMillisecondsSinceEpoch(lastSeenMs),
              isActive: true,
            ));
          }
        }
      });
      
      // Sort by distance
      nearbyList.sort((a, b) => a.distance.compareTo(b.distance));
      _usersStreamController.add(nearbyList);
    });

    // Listen for requests (both incoming and outgoing)
    _requestsSub?.cancel();
    _requestsSub = _db.ref('requests').onValue.listen((event) {
      if (event.snapshot.value == null) {
        _requestsStreamController.add([]);
        return;
      }
      
      final Map<dynamic, dynamic> reqMap = event.snapshot.value as Map<dynamic, dynamic>;
      final List<ConnectionRequest> reqList = [];
      
      reqMap.forEach((key, value) {
        final data = value as Map<dynamic, dynamic>;
        final fromUserId = data['fromUserId']?.toString();
        final toUserId = data['toUserId']?.toString();
        
        // Only care about requests involving current user
        if (fromUserId == currentUser.id || toUserId == currentUser.id) {
          reqList.add(ConnectionRequest(
            id: key.toString(),
            fromUserId: fromUserId ?? '',
            fromUserName: data['fromUserName']?.toString() ?? '',
            fromUserPhone: data['fromUserPhone']?.toString() ?? '',
            fromUserGender: data['fromUserGender']?.toString() ?? '',
            fromUserPhotoPath: data['fromUserPhotoPath']?.toString(),
            fromUserInstagramId: data['fromUserInstagramId']?.toString(),
            toUserId: toUserId ?? '',
            toUserName: data['toUserName']?.toString() ?? 'Unknown',
            toUserPhone: data['toUserPhone']?.toString() ?? '',
            toUserGender: data['toUserGender']?.toString() ?? 'female',
            toUserPhotoPath: data['toUserPhotoPath']?.toString(),
            toUserInstagramId: data['toUserInstagramId']?.toString(),
            status: data['status']?.toString() ?? 'pending',
            timestamp: DateTime.fromMillisecondsSinceEpoch(data['timestamp'] as int? ?? 0),
          ));
        }
      });
      
      _requestsStreamController.add(reqList);
    });
  }

  @override
  Future<void> goOffline() async {
    _isActive = false;
    _heartbeatTimer?.cancel();
    _usersSub?.cancel();
    _requestsSub?.cancel();
    
    if (_currentUser != null) {
      await _db.ref('active_users/${_currentUser!.id}').remove();
    }
  }

  @override
  Future<void> sendRequest(ConnectionRequest request) async {
    await _db.ref('requests/${request.id}').set(_sanitizeMap({
      'fromUserId': request.fromUserId,
      'fromUserName': request.fromUserName,
      'fromUserPhone': request.fromUserPhone,
      'fromUserGender': request.fromUserGender,
      'fromUserPhotoPath': request.fromUserPhotoPath,
      'fromUserInstagramId': request.fromUserInstagramId,
      'toUserId': request.toUserId,
      'toUserName': request.toUserName,
      'toUserPhone': request.toUserPhone,
      'toUserGender': request.toUserGender,
      'toUserPhotoPath': request.toUserPhotoPath,
      'toUserInstagramId': request.toUserInstagramId,
      'status': request.status,
      'timestamp': request.timestamp.millisecondsSinceEpoch,
    }));
  }

  @override
  Future<void> respondToRequest(String requestId, String status) async {
    await _db.ref('requests/$requestId').update({
      'status': status,
    });
  }

  Map<String, dynamic> _sanitizeMap(Map<String, dynamic> map) {
    return Map<String, dynamic>.from(map)..removeWhere((key, value) => value == null);
  }
}
