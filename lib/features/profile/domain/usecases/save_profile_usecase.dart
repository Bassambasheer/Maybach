import '../../data/models/user_model.dart';
import '../repositories/profile_repository.dart';

class SaveProfileUseCase {
  final ProfileRepository repository;
  SaveProfileUseCase(this.repository);
  Future<void> call(UserModel user) => repository.saveProfile(user);
}
