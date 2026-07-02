import 'package:equatable/equatable.dart';

class NearbyUser extends Equatable {
  final String id;
  final String name;
  final String phone;
  final String gender; // 'male' or 'female'
  final String? photoPath;
  final String? instagramId;
  final double distance; // in meters
  final double latitude;
  final double longitude;
  final DateTime lastSeen;
  final bool isActive;

  const NearbyUser({
    required this.id,
    required this.name,
    required this.phone,
    required this.gender,
    this.photoPath,
    this.instagramId,
    required this.distance,
    required this.latitude,
    required this.longitude,
    required this.lastSeen,
    this.isActive = true,
  });

  NearbyUser copyWith({
    String? id,
    String? name,
    String? phone,
    String? gender,
    String? photoPath,
    String? instagramId,
    double? distance,
    double? latitude,
    double? longitude,
    DateTime? lastSeen,
    bool? isActive,
  }) {
    return NearbyUser(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      gender: gender ?? this.gender,
      photoPath: photoPath ?? this.photoPath,
      instagramId: instagramId ?? this.instagramId,
      distance: distance ?? this.distance,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      lastSeen: lastSeen ?? this.lastSeen,
      isActive: isActive ?? this.isActive,
    );
  }

  String get distanceText {
    if (distance < 1000) {
      return '${distance.toInt()}m away';
    }
    return '${(distance / 1000).toStringAsFixed(1)}km away';
  }

  @override
  List<Object?> get props => [id, name, phone, gender, photoPath, instagramId, distance, latitude, longitude, lastSeen, isActive];
}
