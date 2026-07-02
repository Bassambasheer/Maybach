import 'dart:async';
import 'package:maybach/features/nearby/domain/entities/nearby_user.dart';
import 'package:maybach/features/profile/data/models/user_model.dart';
import 'package:maybach/features/nearby/data/models/connection_request_model.dart';
import 'location_service.dart';

abstract class NearbySyncService {
  Future<void> goActive(UserModel currentUser, LocationData location);
  Future<void> goOffline();
  Stream<List<NearbyUser>> get nearbyUsersStream;
  Future<void> sendRequest(ConnectionRequest request);
  Future<void> respondToRequest(String requestId, String status);
  Stream<List<ConnectionRequest>> get requestsStream;
  bool get isActive;
}
