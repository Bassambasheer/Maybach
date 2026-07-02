import 'package:equatable/equatable.dart';
import 'package:hive/hive.dart';

class ConnectionRequest extends Equatable {
  final String id;
  final String fromUserId;
  final String fromUserName;
  final String fromUserPhone;
  final String fromUserGender;
  final String? fromUserPhotoPath;
  final String? fromUserInstagramId;
  final String toUserId;
  final String toUserName;
  final String toUserPhone;
  final String toUserGender;
  final String? toUserPhotoPath;
  final String? toUserInstagramId;
  final String status; // 'pending', 'accepted', 'rejected'
  final DateTime timestamp;

  const ConnectionRequest({
    required this.id,
    required this.fromUserId,
    required this.fromUserName,
    required this.fromUserPhone,
    required this.fromUserGender,
    this.fromUserPhotoPath,
    this.fromUserInstagramId,
    required this.toUserId,
    required this.toUserName,
    required this.toUserPhone,
    required this.toUserGender,
    this.toUserPhotoPath,
    this.toUserInstagramId,
    required this.status,
    required this.timestamp,
  });

  ConnectionRequest copyWith({String? status}) {
    return ConnectionRequest(
      id: id,
      fromUserId: fromUserId,
      fromUserName: fromUserName,
      fromUserPhone: fromUserPhone,
      fromUserGender: fromUserGender,
      fromUserPhotoPath: fromUserPhotoPath,
      fromUserInstagramId: fromUserInstagramId,
      toUserId: toUserId,
      toUserName: toUserName,
      toUserPhone: toUserPhone,
      toUserGender: toUserGender,
      toUserPhotoPath: toUserPhotoPath,
      toUserInstagramId: toUserInstagramId,
      status: status ?? this.status,
      timestamp: timestamp,
    );
  }

  bool get isPending => status == 'pending';
  bool get isAccepted => status == 'accepted';
  bool get isRejected => status == 'rejected';

  @override
  List<Object?> get props => [id, fromUserId, toUserId, status, timestamp];
}

class ConnectionRequestAdapter extends TypeAdapter<ConnectionRequest> {
  @override
  final int typeId = 2;

  @override
  ConnectionRequest read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (int i = 0; i < numOfFields; i++) {
      fields[reader.readByte()] = reader.read();
    }
    return ConnectionRequest(
      id: fields[0] as String,
      fromUserId: fields[1] as String,
      fromUserName: fields[2] as String,
      fromUserPhone: fields[3] as String,
      fromUserGender: fields[4] as String,
      fromUserPhotoPath: fields[5] as String?,
      toUserId: fields[6] as String,
      status: fields[7] as String,
      timestamp: DateTime.fromMillisecondsSinceEpoch(fields[8] as int),
      fromUserInstagramId: numOfFields > 9 ? fields[9] as String? : null,
      toUserName: numOfFields > 10 ? fields[10] as String : 'Unknown',
      toUserPhone: numOfFields > 11 ? fields[11] as String : '',
      toUserGender: numOfFields > 12 ? fields[12] as String : 'female',
      toUserPhotoPath: numOfFields > 13 ? fields[13] as String? : null,
      toUserInstagramId: numOfFields > 14 ? fields[14] as String? : null,
    );
  }

  @override
  void write(BinaryWriter writer, ConnectionRequest obj) {
    writer.writeByte(15);
    writer.writeByte(0); writer.write(obj.id);
    writer.writeByte(1); writer.write(obj.fromUserId);
    writer.writeByte(2); writer.write(obj.fromUserName);
    writer.writeByte(3); writer.write(obj.fromUserPhone);
    writer.writeByte(4); writer.write(obj.fromUserGender);
    writer.writeByte(5); writer.write(obj.fromUserPhotoPath);
    writer.writeByte(6); writer.write(obj.toUserId);
    writer.writeByte(7); writer.write(obj.status);
    writer.writeByte(8); writer.write(obj.timestamp.millisecondsSinceEpoch);
    writer.writeByte(9); writer.write(obj.fromUserInstagramId);
    writer.writeByte(10); writer.write(obj.toUserName);
    writer.writeByte(11); writer.write(obj.toUserPhone);
    writer.writeByte(12); writer.write(obj.toUserGender);
    writer.writeByte(13); writer.write(obj.toUserPhotoPath);
    writer.writeByte(14); writer.write(obj.toUserInstagramId);
  }
}
