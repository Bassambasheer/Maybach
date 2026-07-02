import '../../domain/repositories/profile_repository.dart';
import '../datasources/profile_local_datasource.dart';
import '../models/user_model.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  final ProfileLocalDatasource localDatasource;

  ProfileRepositoryImpl({required this.localDatasource});

  @override
  UserModel? getProfile() => localDatasource.getProfile();

  @override
  Future<void> saveProfile(UserModel user) => localDatasource.saveProfile(user);

  @override
  Future<void> clearProfile() => localDatasource.clearProfile();

  @override
  bool hasProfile() => localDatasource.hasProfile();
}
