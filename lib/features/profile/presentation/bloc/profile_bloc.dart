import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../../data/models/user_model.dart';
import '../../domain/usecases/get_profile_usecase.dart';
import '../../domain/usecases/save_profile_usecase.dart';
import '../../domain/usecases/clear_profile_usecase.dart';
import 'profile_event.dart';
import 'profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final GetProfileUseCase getProfileUseCase;
  final SaveProfileUseCase saveProfileUseCase;
  final ClearProfileUseCase clearProfileUseCase;

  ProfileBloc({
    required this.getProfileUseCase,
    required this.saveProfileUseCase,
    required this.clearProfileUseCase,
  }) : super(ProfileInitial()) {
    on<LoadProfile>(_onLoadProfile);
    on<SaveProfile>(_onSaveProfile);
    on<UpdateProfile>(_onUpdateProfile);
    on<ClearProfile>(_onClearProfile);
  }

  void _onLoadProfile(LoadProfile event, Emitter<ProfileState> emit) {
    emit(ProfileLoading());
    try {
      final user = getProfileUseCase();
      if (user != null) {
        emit(ProfileLoaded(user));
      } else {
        emit(ProfileNotFound());
      }
    } catch (e) {
      emit(ProfileError(e.toString()));
    }
  }

  Future<UserModel> _uploadPhotoIfNeeded(UserModel user) async {
    if (user.photoPath != null && !user.photoPath!.startsWith('http')) {
      final file = File(user.photoPath!);
      if (await file.exists()) {
        try {
          final storageRef = FirebaseStorage.instance.ref().child('users/${user.id}/profile.jpg');
          await storageRef.putFile(file);
          final downloadUrl = await storageRef.getDownloadURL();
          return user.copyWith(photoPath: downloadUrl);
        } catch (e) {
          // If upload fails, just return original user
          return user;
        }
      }
    }
    return user;
  }

  Future<void> _onSaveProfile(SaveProfile event, Emitter<ProfileState> emit) async {
    emit(ProfileLoading());
    try {
      final userToSave = await _uploadPhotoIfNeeded(event.user);
      await saveProfileUseCase(userToSave);
      emit(ProfileSaved(userToSave));
    } catch (e) {
      emit(ProfileError(e.toString()));
    }
  }

  Future<void> _onUpdateProfile(UpdateProfile event, Emitter<ProfileState> emit) async {
    emit(ProfileLoading());
    try {
      final userToSave = await _uploadPhotoIfNeeded(event.user);
      await saveProfileUseCase(userToSave);
      emit(ProfileLoaded(userToSave));
    } catch (e) {
      emit(ProfileError(e.toString()));
    }
  }

  Future<void> _onClearProfile(ClearProfile event, Emitter<ProfileState> emit) async {
    try {
      await clearProfileUseCase();
      emit(ProfileNotFound());
    } catch (e) {
      emit(ProfileError(e.toString()));
    }
  }
}
