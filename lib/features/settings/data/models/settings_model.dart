import 'package:equatable/equatable.dart';
import 'package:hive/hive.dart';

class SettingsModel extends Equatable {
  final bool isActive;
  final bool isDarkMode;
  final bool useMockLocation;
  final bool hasSeenOnboarding;

  const SettingsModel({
    this.isActive = false,
    this.isDarkMode = false,
    this.useMockLocation = false,
    this.hasSeenOnboarding = false,
  });

  SettingsModel copyWith({
    bool? isActive,
    bool? isDarkMode,
    bool? useMockLocation,
    bool? hasSeenOnboarding,
  }) {
    return SettingsModel(
      isActive: isActive ?? this.isActive,
      isDarkMode: isDarkMode ?? this.isDarkMode,
      useMockLocation: useMockLocation ?? this.useMockLocation,
      hasSeenOnboarding: hasSeenOnboarding ?? this.hasSeenOnboarding,
    );
  }

  @override
  List<Object?> get props => [
    isActive,
    isDarkMode,
    useMockLocation,
    hasSeenOnboarding,
  ];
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
      hasSeenOnboarding: fields[3] as bool? ?? false,
    );
  }

  @override
  void write(BinaryWriter writer, SettingsModel obj) {
    writer.writeByte(4);
    writer.writeByte(0);
    writer.write(obj.isActive);
    writer.writeByte(1);
    writer.write(obj.isDarkMode);
    writer.writeByte(2);
    writer.write(obj.useMockLocation);
    writer.writeByte(3);
    writer.write(obj.hasSeenOnboarding);
  }
}
