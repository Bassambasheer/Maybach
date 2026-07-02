import 'package:equatable/equatable.dart';
import '../../domain/entities/nearby_user.dart';
import '../../data/models/connection_request_model.dart';

abstract class NearbyEvent extends Equatable {
  const NearbyEvent();
  @override
  List<Object?> get props => [];
}

class StartDiscovery extends NearbyEvent {}

class StopDiscovery extends NearbyEvent {}

class NearbyUsersUpdated extends NearbyEvent {
  final List<NearbyUser> users;
  const NearbyUsersUpdated(this.users);
  @override
  List<Object?> get props => [users];
}

class SendConnectionRequest extends NearbyEvent {
  final NearbyUser toUser;
  const SendConnectionRequest(this.toUser);
  @override
  List<Object?> get props => [toUser];
}

class RespondToRequest extends NearbyEvent {
  final String requestId;
  final bool accept;
  const RespondToRequest({required this.requestId, required this.accept});
  @override
  List<Object?> get props => [requestId, accept];
}

class RequestsUpdated extends NearbyEvent {
  final List<ConnectionRequest> requests;
  const RequestsUpdated(this.requests);
  @override
  List<Object?> get props => [requests];
}

class RefreshNearby extends NearbyEvent {}
