import 'package:equatable/equatable.dart';

class UserEntity extends Equatable {
  final String id;
  final String name;
  final String phone;
  final String gender;
  final String? photoPath;
  final String? instagramId;

  const UserEntity({
    required this.id,
    required this.name,
    required this.phone,
    required this.gender,
    this.photoPath,
    this.instagramId,
  });

  @override
  List<Object?> get props => [id, name, phone, gender, photoPath, instagramId];
}
