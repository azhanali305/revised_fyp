import 'package:hive_ce_flutter/hive_ce_flutter.dart';

part 'safe_zone_model.g.dart';

@HiveType(typeId: 10)
class SafeZoneModel {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String patientId;
  @HiveField(2)
  final String name; // "Home"
  @HiveField(3)
  final double latitude;
  @HiveField(4)
  final double longitude;
  @HiveField(5)
  final double radiusMeters;
  @HiveField(6)
  final DateTime createdAt;

  SafeZoneModel({
    required this.id,
    required this.patientId,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.radiusMeters,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'patientId': patientId,
      'name': name,
      'latitude': latitude,
      'longitude': longitude,
      'radiusMeters': radiusMeters,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory SafeZoneModel.fromMap(Map<dynamic, dynamic> map) {
    return SafeZoneModel(
      id: map['id'] as String,
      patientId: map['patientId'] as String,
      name: map['name'] as String,
      latitude: (map['latitude'] as num).toDouble(),
      longitude: (map['longitude'] as num).toDouble(),
      radiusMeters: (map['radiusMeters'] as num).toDouble(),
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }

  SafeZoneModel copyWith({
    String? name,
    double? latitude,
    double? longitude,
    double? radiusMeters,
  }) {
    return SafeZoneModel(
      id: id,
      patientId: patientId,
      name: name ?? this.name,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      radiusMeters: radiusMeters ?? this.radiusMeters,
      createdAt: createdAt,
    );
  }
}