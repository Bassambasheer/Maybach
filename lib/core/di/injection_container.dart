import 'package:get_it/get_it.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:maybach/core/constants/app_constants.dart';
import 'package:maybach/core/services/firebase_sync_service.dart';
import 'package:maybach/core/services/location_service.dart';
import 'package:maybach/core/services/location_service_impl.dart';
import 'package:maybach/core/services/nearby_sync_service.dart';
import 'package:maybach/features/nearby/data/models/connection_request_model.dart';
import 'package:maybach/features/nearby/presentation/bloc/nearby_bloc.dart';
import 'package:maybach/features/profile/data/datasources/profile_local_datasource.dart';
import 'package:maybach/features/profile/data/models/user_model.dart';
import 'package:maybach/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:maybach/features/profile/domain/repositories/profile_repository.dart';
import 'package:maybach/features/profile/domain/usecases/clear_profile_usecase.dart';
import 'package:maybach/features/profile/domain/usecases/get_profile_usecase.dart';
import 'package:maybach/features/profile/domain/usecases/save_profile_usecase.dart';
import 'package:maybach/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:maybach/features/settings/data/datasources/settings_local_datasource.dart';
import 'package:maybach/features/settings/data/models/settings_model.dart';
import 'package:maybach/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:maybach/features/settings/domain/repositories/settings_repository.dart';
import 'package:maybach/features/settings/domain/usecases/get_settings_usecase.dart';
import 'package:maybach/features/settings/domain/usecases/save_settings_usecase.dart';
import 'package:maybach/features/settings/presentation/bloc/settings_bloc.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // Hive Registration
  Hive.registerAdapter(UserModelAdapter());
  Hive.registerAdapter(SettingsModelAdapter());
  Hive.registerAdapter(ConnectionRequestAdapter());

  final profileBox = await Hive.openBox<UserModel>(AppConstants.profileBoxName);
  final settingsBox = await Hive.openBox<SettingsModel>(
    AppConstants.settingsBoxName,
  );
  final requestsBox = await Hive.openBox<ConnectionRequest>(
    AppConstants.requestsBoxName,
  );

  // Services
  sl.registerLazySingleton<LocationService>(() => LocationServiceImpl());
  sl.registerLazySingleton<NearbySyncService>(() => FirebaseSyncService());

  // Datasources
  sl.registerLazySingleton<ProfileLocalDatasource>(
    () => ProfileLocalDatasourceImpl(profileBox: profileBox),
  );
  sl.registerLazySingleton<SettingsLocalDatasource>(
    () => SettingsLocalDatasourceImpl(settingsBox: settingsBox),
  );

  // Repositories
  sl.registerLazySingleton<ProfileRepository>(
    () => ProfileRepositoryImpl(localDatasource: sl()),
  );
  sl.registerLazySingleton<SettingsRepository>(
    () => SettingsRepositoryImpl(localDatasource: sl()),
  );

  // Use Cases
  sl.registerLazySingleton(() => GetProfileUseCase(sl()));
  sl.registerLazySingleton(() => SaveProfileUseCase(sl()));
  sl.registerLazySingleton(() => ClearProfileUseCase(sl()));

  sl.registerLazySingleton(() => GetSettingsUseCase(sl()));
  sl.registerLazySingleton(() => SaveSettingsUseCase(sl()));

  // BLoCs
  sl.registerFactory(
    () => ProfileBloc(
      getProfileUseCase: sl(),
      saveProfileUseCase: sl(),
      clearProfileUseCase: sl(),
    ),
  );

  sl.registerFactory(
    () => SettingsBloc(getSettingsUseCase: sl(), saveSettingsUseCase: sl()),
  );

  sl.registerFactory(
    () => NearbyBloc(syncService: sl(), locationService: sl()),
  );
}
