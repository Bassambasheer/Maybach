import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  final String message;
  const Failure(this.message);
  @override
  List<Object?> get props => [message];
}

class StorageFailure extends Failure {
  const StorageFailure([super.message = 'Storage operation failed']);
}

class LocationFailure extends Failure {
  const LocationFailure([super.message = 'Location service failed']);
}

class PermissionFailure extends Failure {
  const PermissionFailure([super.message = 'Permission denied']);
}

class ProfileNotFoundFailure extends Failure {
  const ProfileNotFoundFailure([super.message = 'Profile not found']);
}
