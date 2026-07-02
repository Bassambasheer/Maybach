import 'package:hive/hive.dart';
import 'package:maybach/core/constants/app_constants.dart';
import '../models/user_model.dart';

abstract class ProfileLocalDatasource {
  UserModel? getProfile();
  Future<void> saveProfile(UserModel user);
  Future<void> clearProfile();
  bool hasProfile();
}

class ProfileLocalDatasourceImpl implements ProfileLocalDatasource {
  final Box<UserModel> profileBox;

  ProfileLocalDatasourceImpl({required this.profileBox});

  @override
  UserModel? getProfile() {
    return profileBox.get(AppConstants.profileKey);
  }

  @override
  Future<void> saveProfile(UserModel user) async {
    await profileBox.put(AppConstants.profileKey, user);
  }

  @override
  Future<void> clearProfile() async {
    await profileBox.delete(AppConstants.profileKey);
  }

  @override
  bool hasProfile() {
    return profileBox.containsKey(AppConstants.profileKey);
  }
}
