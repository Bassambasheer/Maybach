import '../../data/models/settings_model.dart';

abstract class SettingsRepository {
  SettingsModel getSettings();
  Future<void> saveSettings(SettingsModel settings);
}
