// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'quote_folder.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class QuoteFolderAdapter extends TypeAdapter<QuoteFolderModel> {
  @override
  final int typeId = 2;

  @override
  QuoteFolderModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return QuoteFolderModel(
      folderName: fields[0] as String,
      quotes: (fields[1] as List).cast<QuoteModel>(),
    );
  }

  @override
  void write(BinaryWriter writer, QuoteFolderModel obj) {
    writer
      ..writeByte(2)
      ..writeByte(0)
      ..write(obj.folderName)
      ..writeByte(1)
      ..write(obj.quotes);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is QuoteFolderAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
