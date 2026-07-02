import 'package:equatable/equatable.dart';
import 'package:hive/hive.dart';

class SettingsModel extends Equatable {
  final bool isActive;
  final bool isDarkMode;
  final bool useMockLocation;

  const SettingsModel({
    this.isActive = false,
    this.isDarkMode = false,
    this.useMockLocation = true,
  });

  SettingsModel copyWith({
    bool? isActive,
    bool? isDarkMode,
    bool? useMockLocation,
  }) {
    return SettingsModel(
      isActive: isActive ?? this.isActive,
      isDarkMode: isDarkMode ?? this.isDarkMode,
      useMockLocation: useMockLocation ?? this.useMockLocation,
    );
  }

  @override
  List<Object?> get props => [isActive, isDarkMode, useMockLocation];
}

class SettingsModelAdapter extends TypeAdapter<SettingsModel> {
  @override
  final int typeId = 1;

  @override
  SettingsModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (int i = 0; i < numOfFields; i++) {
      fields[reader.readByte()] = reader.read();
    }
    return SettingsModel(
      isActive: fields[0] as bool? ?? false,
      isDarkMode: fields[1] as bool? ?? false,
      useMockLocation: fields[2] as bool? ?? true,
    );
  }

  @override
  void write(BinaryWriter writer, SettingsModel obj) {
    writer.writeByte(3);
    writer.writeByte(0);
    writer.write(obj.isActive);
    writer.writeByte(1);
    writer.write(obj.isDarkMode);
    writer.writeByte(2);
    writer.write(obj.useMockLocation);
  }
}
