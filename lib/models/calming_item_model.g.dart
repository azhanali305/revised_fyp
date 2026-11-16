// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'calming_item_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class CalmingItemModelAdapter extends TypeAdapter<CalmingItemModel> {
  @override
  final typeId = 2;

  @override
  CalmingItemModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CalmingItemModel(
      id: fields[0] as String,
      patientId: fields[1] as String,
      title: fields[2] as String,
      type: fields[3] as String,
      audioPath: fields[4] as String?,
      isAsset: fields[5] == null ? false : fields[5] as bool,
      createdAt: fields[10] as DateTime,
      videoPath: fields[11] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, CalmingItemModel obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.patientId)
      ..writeByte(2)
      ..write(obj.title)
      ..writeByte(3)
      ..write(obj.type)
      ..writeByte(4)
      ..write(obj.audioPath)
      ..writeByte(5)
      ..write(obj.isAsset)
      ..writeByte(10)
      ..write(obj.createdAt)
      ..writeByte(11)
      ..write(obj.videoPath);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CalmingItemModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
