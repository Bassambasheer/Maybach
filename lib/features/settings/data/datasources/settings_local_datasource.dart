import 'package:hive/hive.dart';
import 'package:maybach/core/constants/app_constants.dart';
import '../models/settings_model.dart';

abstract class SettingsLocalDatasource {
  SettingsModel getSettings();
  Future<void> saveSettings(SettingsModel settings);
}

class SettingsLocalDatasourceImpl implements SettingsLocalDatasource {
  final Box<SettingsModel> settingsBox;

  SettingsLocalDatasourceImpl({required this.settingsBox});

  @override
  SettingsModel getSettings() {
    return settingsBox.get(AppConstants.settingsKey, defaultValue: const SettingsModel())!;
  }

  @override
  Future<void> saveSettings(SettingsModel settings) async {
    await settingsBox.put(AppConstants.settingsKey, settings);
  }
}
