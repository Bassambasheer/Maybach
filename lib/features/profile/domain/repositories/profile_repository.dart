import '../../data/models/user_model.dart';

abstract class ProfileRepository {
  UserModel? getProfile();
  Future<void> saveProfile(UserModel user);
  Future<void> clearProfile();
  bool hasProfile();
}
