import '../../domain/repositories/settings_repository.dart';
import '../datasources/settings_local_datasource.dart';
import '../models/settings_model.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  final SettingsLocalDatasource localDatasource;

  SettingsRepositoryImpl({required this.localDatasource});

  @override
  SettingsModel getSettings() => localDatasource.getSettings();

  @override
  Future<void> saveSettings(SettingsModel settings) => localDatasource.saveSettings(settings);
}
