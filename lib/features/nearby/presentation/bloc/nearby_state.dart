import 'package:equatable/equatable.dart';
import '../../domain/entities/nearby_user.dart';
import '../../data/models/connection_request_model.dart';

abstract class NearbyState extends Equatable {
  const NearbyState();
  @override
  List<Object?> get props => [];
}

class NearbyInitial extends NearbyState {}

class NearbyLoading extends NearbyState {}

class NearbyActive extends NearbyState {
  final List<NearbyUser> nearbyUsers;
  final List<ConnectionRequest> incomingRequests;
  final List<ConnectionRequest> sentRequests;
  final bool isDiscovering;

  const NearbyActive({
    this.nearbyUsers = const [],
    this.incomingRequests = const [],
    this.sentRequests = const [],
    this.isDiscovering = false,
  });

  NearbyActive copyWith({
    List<NearbyUser>? nearbyUsers,
    List<ConnectionRequest>? incomingRequests,
    List<ConnectionRequest>? sentRequests,
    bool? isDiscovering,
  }) {
    return NearbyActive(
      nearbyUsers: nearbyUsers ?? this.nearbyUsers,
      incomingRequests: incomingRequests ?? this.incomingRequests,
      sentRequests: sentRequests ?? this.sentRequests,
      isDiscovering: isDiscovering ?? this.isDiscovering,
    );
  }

  /// Check if a request has been sent to a specific user
  bool hasRequestTo(String userId) {
    return sentRequests.any((r) => r.toUserId == userId);
  }

  /// Check if a request from a specific user has been accepted
  bool isAcceptedFrom(String userId) {
    return incomingRequests.any((r) => r.fromUserId == userId && r.isAccepted);
  }

  /// Get request status for a user (from perspective of current user)
  String? getRequestStatusTo(String userId) {
    final req = sentRequests.cast<ConnectionRequest?>().firstWhere(
      (r) => r!.toUserId == userId,
      orElse: () => null,
    );
    return req?.status;
  }

  @override
  List<Object?> get props => [nearbyUsers, incomingRequests, sentRequests, isDiscovering];
}

class NearbyInactive extends NearbyState {
  final List<ConnectionRequest> incomingRequests;
  final List<ConnectionRequest> sentRequests;
  const NearbyInactive({
    this.incomingRequests = const [],
    this.sentRequests = const [],
  });
  @override
  List<Object?> get props => [incomingRequests, sentRequests];
}

class NearbyError extends NearbyState {
  final String message;
  const NearbyError(this.message);
  @override
  List<Object?> get props => [message];
}
