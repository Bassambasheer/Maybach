import 'package:equatable/equatable.dart';
import 'package:hive/hive.dart';

class UserModel extends Equatable {
  final String id;
  final String name;
  final String phone;
  final String gender; // 'male' or 'female'
  final String? photoPath;
  final String? instagramId;

  const UserModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.gender,
    this.photoPath,
    this.instagramId,
  });

  UserModel copyWith({
    String? id,
    String? name,
    String? phone,
    String? gender,
    String? photoPath,
    String? instagramId,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      gender: gender ?? this.gender,
      photoPath: photoPath ?? this.photoPath,
      instagramId: instagramId ?? this.instagramId,
    );
  }

  @override
  List<Object?> get props => [id, name, phone, gender, photoPath, instagramId];
}

class UserModelAdapter extends TypeAdapter<UserModel> {
  @override
  final int typeId = 0;

  @override
  UserModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (int i = 0; i < numOfFields; i++) {
      fields[reader.readByte()] = reader.read();
    }
    return UserModel(
      id: fields[0] as String,
      name: fields[1] as String,
      phone: fields[2] as String,
      gender: fields[3] as String? ?? 'male',
      photoPath: fields[4] as String?,
      instagramId: fields[5] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, UserModel obj) {
    writer.writeByte(6);
    writer.writeByte(0);
    writer.write(obj.id);
    writer.writeByte(1);
    writer.write(obj.name);
    writer.writeByte(2);
    writer.write(obj.phone);
    writer.writeByte(3);
    writer.write(obj.gender);
    writer.writeByte(4);
    writer.write(obj.photoPath);
    writer.writeByte(5);
    writer.write(obj.instagramId);
  }
}
