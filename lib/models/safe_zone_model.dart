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

  // --- Return point (new) -------------------------------------------------
  // A fixed spot INSIDE the zone (e.g. "Front door") that the patient is
  // guided back to. Nullable so zones saved before this feature still load;
  // when not set, guidance falls back to the zone center.
  @HiveField(7)
  final double? returnLat;
  @HiveField(8)
  final double? returnLng;
  @HiveField(9)
  final String? returnLabel;

  SafeZoneModel({
    required this.id,
    required this.patientId,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.radiusMeters,
    required this.createdAt,
    this.returnLat,
    this.returnLng,
    this.returnLabel,
  });

  bool get hasReturnPoint => returnLat != null && returnLng != null;

  /// Where guidance points to.
  double get targetLat => returnLat ?? latitude;
  double get targetLng => returnLng ?? longitude;
  String get targetLabel {
    final l = returnLabel?.trim();
    return (l != null && l.isNotEmpty) ? l : name;
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'patientId': patientId,
      'name': name,
      'latitude': latitude,
      'longitude': longitude,
      'radiusMeters': radiusMeters,
      'createdAt': createdAt.toIso8601String(),
      'returnLat': returnLat,
      'returnLng': returnLng,
      'returnLabel': returnLabel,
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
      returnLat: (map['returnLat'] as num?)?.toDouble(),
      returnLng: (map['returnLng'] as num?)?.toDouble(),
      returnLabel: map['returnLabel'] as String?,
    );
  }

  SafeZoneModel copyWith({
    String? name,
    double? latitude,
    double? longitude,
    double? radiusMeters,
    double? returnLat,
    double? returnLng,
    String? returnLabel,
    bool clearReturnPoint = false,
  }) {
    return SafeZoneModel(
      id: id,
      patientId: patientId,
      name: name ?? this.name,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      radiusMeters: radiusMeters ?? this.radiusMeters,
      createdAt: createdAt,
      returnLat: clearReturnPoint ? null : (returnLat ?? this.returnLat),
      returnLng: clearReturnPoint ? null : (returnLng ?? this.returnLng),
      returnLabel: clearReturnPoint ? null : (returnLabel ?? this.returnLabel),
    );
  }
}