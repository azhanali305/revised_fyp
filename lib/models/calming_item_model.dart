import 'package:hive_ce_flutter/hive_ce_flutter.dart';

part 'calming_item_model.g.dart';

// HiveField indexes 6, 7, 8 and 9 (durationMinutes, breatheInSeconds,
// holdSeconds, breatheOutSeconds) were removed. NEVER reuse those indexes
// for new fields — use 11 or higher.
@HiveType(typeId: 2)
class CalmingItemModel {
  /// Canonical values stored in [type].
  static const String typeAudio = 'audio';
  static const String typeVideo = 'video';

  /// Extensions the caregiver may upload for each type (lowercase, no dot).
  static const List<String> audioExtensions = [
    'mp3', 'wav', 'm4a', 'aac', 'ogg', 'flac',
  ];
  static const List<String> videoExtensions = [
    'mp4', 'mov', 'mkv', 'webm', '3gp',
  ];

  @HiveField(0)
  final String id;
  @HiveField(1)
  final String patientId;
  @HiveField(2)
  final String title;

  /// [typeAudio] or [typeVideo].
  @HiveField(3)
  final String type;

  /// Path of the uploaded audio file (only set when [type] is audio).
  @HiveField(4)
  final String? audioPath;
  @HiveField(5)
  final bool isAsset;
  @HiveField(10)
  final DateTime createdAt;

  /// Path of the uploaded video file (only set when [type] is video).
  /// New field — index 11 was never used before, so existing data is safe.
  @HiveField(11)
  final String? videoPath;

  CalmingItemModel({
    required this.id,
    required this.patientId,
    required this.title,
    required this.type,
    this.audioPath,
    this.isAsset = false,
    required this.createdAt,
    this.videoPath,
  });

  bool get isVideo => type == typeVideo;

  /// The file to play for this item, whichever type it is.
  String? get mediaPath => isVideo ? videoPath : audioPath;
}