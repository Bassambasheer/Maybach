import 'package:equatable/equatable.dart';
import '../../../profile/data/models/user_model.dart';

abstract class ProfileEvent extends Equatable {
  const ProfileEvent();
  @override
  List<Object?> get props => [];
}

class LoadProfile extends ProfileEvent {}

class SaveProfile extends ProfileEvent {
  final UserModel user;
  const SaveProfile(this.user);
  @override
  List<Object?> get props => [user];
}

class UpdateProfile extends ProfileEvent {
  final UserModel user;
  const UpdateProfile(this.user);
  @override
  List<Object?> get props => [user];
}

class ClearProfile extends ProfileEvent {}
