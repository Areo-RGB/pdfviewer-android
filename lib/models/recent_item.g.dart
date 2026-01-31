// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recent_item.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class RecentItemAdapter extends TypeAdapter<RecentItem> {
  @override
  final int typeId = 1;

  @override
  RecentItem read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return RecentItem(
      pdfId: fields[0] as String,
      lastPage: fields[1] as int,
      viewedAt: fields[2] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, RecentItem obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.pdfId)
      ..writeByte(1)
      ..write(obj.lastPage)
      ..writeByte(2)
      ..write(obj.viewedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RecentItemAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
