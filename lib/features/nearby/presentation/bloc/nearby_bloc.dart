import 'dart:async';
import 'package:maybach/core/services/notification_service.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:maybach/core/services/location_service.dart';
import 'package:maybach/core/services/nearby_sync_service.dart';
import 'package:maybach/features/nearby/data/models/connection_request_model.dart';
import 'package:maybach/features/profile/data/models/user_model.dart';
import 'package:uuid/uuid.dart';

import 'nearby_event.dart';
import 'nearby_state.dart';

class NearbyBloc extends Bloc<NearbyEvent, NearbyState> {
  final NearbySyncService syncService;
  final LocationService locationService;
  UserModel? _currentUser;

  StreamSubscription? _nearbySubscription;
  StreamSubscription? _requestsSubscription;

  NearbyBloc({required this.syncService, required this.locationService})
    : super(NearbyInitial()) {
    on<StartDiscovery>(_onStartDiscovery);
    on<StopDiscovery>(_onStopDiscovery);
    on<NearbyUsersUpdated>(_onNearbyUsersUpdated);
    on<SendConnectionRequest>(_onSendRequest);
    on<RespondToRequest>(_onRespondToRequest);
    on<RequestsUpdated>(_onRequestsUpdated);
    on<RefreshNearby>(_onRefresh);
  }

  void setCurrentUser(UserModel user) {
    _currentUser = user;
  }

  Future<void> _onStartDiscovery(
    StartDiscovery event,
    Emitter<NearbyState> emit,
  ) async {
    if (_currentUser == null) {
      emit(const NearbyError('Profile not set up'));
      return;
    }

    final currentInitial = state;
    final incoming = currentInitial is NearbyActive ? currentInitial.incomingRequests : (currentInitial is NearbyInactive ? currentInitial.incomingRequests : <ConnectionRequest>[]);
    final sent = currentInitial is NearbyActive ? currentInitial.sentRequests : (currentInitial is NearbyInactive ? currentInitial.sentRequests : <ConnectionRequest>[]);
    emit(NearbyLoading());

    try {
      // Start location tracking
      await locationService.startTracking();
      final location = await locationService.getCurrentLocation();

      if (location == null) {
        emit(const NearbyError('Could not get location'));
        return;
      }

      // Go active with current location
      await syncService.goActive(_currentUser!, location);

      // Listen to nearby users stream
      _nearbySubscription?.cancel();
      _nearbySubscription = syncService.nearbyUsersStream.listen(
        (users) => add(NearbyUsersUpdated(users)),
      );

      // Listen to requests stream
      _requestsSubscription?.cancel();
      _requestsSubscription = syncService.requestsStream.listen(
        (requests) => add(RequestsUpdated(requests)),
      );

      emit(NearbyActive(isDiscovering: true, incomingRequests: incoming, sentRequests: sent));
    } catch (e) {
      emit(NearbyError('Discovery failed: $e'));
    }
  }

  Future<void> _onStopDiscovery(
    StopDiscovery event,
    Emitter<NearbyState> emit,
  ) async {
    _nearbySubscription?.cancel();
    _requestsSubscription?.cancel();
    await syncService.goOffline();
    await locationService.stopTracking();
    final current = state;
    final incoming = current is NearbyActive ? current.incomingRequests : (current is NearbyInactive ? current.incomingRequests : <ConnectionRequest>[]);
    final sent = current is NearbyActive ? current.sentRequests : (current is NearbyInactive ? current.sentRequests : <ConnectionRequest>[]);
    emit(NearbyInactive(incomingRequests: incoming, sentRequests: sent));
  }

  void _onNearbyUsersUpdated(
    NearbyUsersUpdated event,
    Emitter<NearbyState> emit,
  ) {
    final current = state;
    if (current is NearbyActive) {
      emit(current.copyWith(nearbyUsers: event.users));
    } else {
      emit(NearbyActive(nearbyUsers: event.users, isDiscovering: true));
    }
  }

  Future<void> _onSendRequest(
    SendConnectionRequest event,
    Emitter<NearbyState> emit,
  ) async {
    if (_currentUser == null) return;

    final current = state;
    if (current is NearbyActive) {
      try {
        final request = ConnectionRequest(
          id: const Uuid().v4(),
          fromUserId: _currentUser!.id,
          fromUserName: _currentUser!.name,
          fromUserPhone: _currentUser!.phone,
          fromUserGender: _currentUser!.gender,
          fromUserPhotoPath: _currentUser!.photoPath,
          fromUserInstagramId: _currentUser!.instagramId,
          toUserId: event.toUser.id,
          toUserName: event.toUser.name,
          toUserPhone: event.toUser.phone,
          toUserGender: event.toUser.gender,
          toUserPhotoPath: event.toUser.photoPath,
          toUserInstagramId: event.toUser.instagramId,
          status: 'pending',
          timestamp: DateTime.now(),
        );

        await syncService.sendRequest(request);

        final updatedSent = [...current.sentRequests, request];
        emit(current.copyWith(sentRequests: updatedSent));
      } catch (e) {
        emit(NearbyError('Failed to send request: $e'));
        emit(current); // Restore active state
      }
    }
  }

  Future<void> _onRespondToRequest(
    RespondToRequest event,
    Emitter<NearbyState> emit,
  ) async {
    final current = state;
    if (current is NearbyActive) {
      try {
        final newStatus = event.accept ? 'accepted' : 'rejected';
        await syncService.respondToRequest(event.requestId, newStatus);

        final updatedRequests = current.incomingRequests.map((r) {
          if (r.id == event.requestId) {
            return r.copyWith(status: newStatus);
          }
          return r;
        }).toList();

        emit(current.copyWith(incomingRequests: updatedRequests));
      } catch (e) {
        emit(NearbyError('Failed to respond to request: $e'));
        emit(current); // Restore active state
      }
    }
  }

  void _onRequestsUpdated(RequestsUpdated event, Emitter<NearbyState> emit) {
    final current = state;
    if (current is NearbyActive) {
      // Split requests into incoming and sent based on current user
      final incoming = event.requests
          .where((r) => r.toUserId == _currentUser?.id)
          .toList();
      final sent = event.requests
          .where((r) => r.fromUserId == _currentUser?.id)
          .toList();

      // Check for new incoming pending requests to trigger notification
      for (var req in incoming) {
        if (req.status == 'pending') {
          final bool isNew = !current.incomingRequests.any((r) => r.id == req.id);
          if (isNew) {
            NotificationService().showNotification(
              id: req.id.hashCode,
              title: 'New Connection Request',
              body: '${req.fromUserName} wants to connect with you!',
            );
          }
        }
      }

      emit(current.copyWith(incomingRequests: incoming, sentRequests: sent));
    }
  }

  Future<void> _onRefresh(
    RefreshNearby event,
    Emitter<NearbyState> emit,
  ) async {
    // Re-trigger location update
    if (syncService.isActive && _currentUser != null) {
      final location = await locationService.getCurrentLocation();
      if (location != null) {
        await syncService.goActive(_currentUser!, location);
      }
    }
  }

  @override
  Future<void> close() {
    _nearbySubscription?.cancel();
    _requestsSubscription?.cancel();
    return super.close();
  }
}
