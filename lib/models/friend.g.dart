// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'friend.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class FriendAdapter extends TypeAdapter<Friend> {
  @override
  final int typeId = 0;

  @override
  Friend read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Friend()
      ..id = fields[0] as String
      ..name = fields[1] as String
      ..initials = fields[2] as String
      ..location = fields[3] as String
      ..friendSince = fields[4] as String
      ..birthday = fields[5] as String
      ..rhythmDays = fields[6] as int
      ..primaryChannel = fields[7] as String
      ..secondaryChannel = fields[8] as String
      ..avatarColor = fields[9] as String
      ..webLink = fields[10] as String
      ..webLinkLabel = fields[11] as String
      ..lastContact = fields[12] as DateTime?
      ..contactLog = (fields[13] as List).cast<ContactEntry>()
      ..notes = (fields[14] as List).cast<FriendNote>()
      ..phone = fields[15] as String
      ..email = fields[16] as String
      ..tags = (fields[17] as List).cast<String>()
      ..friendCategory = fields[18] as String?
      ..isHidden = fields[19] as bool? ?? false;
  }

  @override
  void write(BinaryWriter writer, Friend obj) {
    writer
      ..writeByte(20)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.initials)
      ..writeByte(3)
      ..write(obj.location)
      ..writeByte(4)
      ..write(obj.friendSince)
      ..writeByte(5)
      ..write(obj.birthday)
      ..writeByte(6)
      ..write(obj.rhythmDays)
      ..writeByte(7)
      ..write(obj.primaryChannel)
      ..writeByte(8)
      ..write(obj.secondaryChannel)
      ..writeByte(9)
      ..write(obj.avatarColor)
      ..writeByte(10)
      ..write(obj.webLink)
      ..writeByte(11)
      ..write(obj.webLinkLabel)
      ..writeByte(12)
      ..write(obj.lastContact)
      ..writeByte(13)
      ..write(obj.contactLog)
      ..writeByte(14)
      ..write(obj.notes)
      ..writeByte(15)
      ..write(obj.phone)
      ..writeByte(16)
      ..write(obj.email)
      ..writeByte(17)
      ..write(obj.tags)
      ..writeByte(18)
      ..write(obj.friendCategory)
      ..writeByte(19)
      ..write(obj.isHidden);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FriendAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class ContactEntryAdapter extends TypeAdapter<ContactEntry> {
  @override
  final int typeId = 1;

  @override
  ContactEntry read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ContactEntry()
      ..description = fields[0] as String
      ..date = fields[1] as DateTime
      ..channel = fields[2] as String;
  }

  @override
  void write(BinaryWriter writer, ContactEntry obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.description)
      ..writeByte(1)
      ..write(obj.date)
      ..writeByte(2)
      ..write(obj.channel);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ContactEntryAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class FriendNoteAdapter extends TypeAdapter<FriendNote> {
  @override
  final int typeId = 2;

  @override
  FriendNote read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return FriendNote()
      ..category = fields[0] as String
      ..text = fields[1] as String
      ..subText = fields[2] as String
      ..createdAt = fields[3] as DateTime
      ..reminderDate = fields[4] as DateTime?;
  }

  @override
  void write(BinaryWriter writer, FriendNote obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.category)
      ..writeByte(1)
      ..write(obj.text)
      ..writeByte(2)
      ..write(obj.subText)
      ..writeByte(3)
      ..write(obj.createdAt)
      ..writeByte(4)
      ..write(obj.reminderDate);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FriendNoteAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
