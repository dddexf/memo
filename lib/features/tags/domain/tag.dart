import '../../../core/utils/date_time_codec.dart';

class Tag {
  const Tag({
    required this.id,
    required this.name,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory Tag.fromMap(Map<String, Object?> map) {
    return Tag(
      id: map['id'] as String,
      name: map['name'] as String,
      createdAt: DateTimeCodec.decode(map['created_at'] as String),
      updatedAt: DateTimeCodec.decode(map['updated_at'] as String),
    );
  }

  Map<String, Object?> toMap() {
    return <String, Object?>{
      'id': id,
      'name': name,
      'created_at': DateTimeCodec.encode(createdAt),
      'updated_at': DateTimeCodec.encode(updatedAt),
    };
  }
}

class NoteTag {
  const NoteTag({required this.noteId, required this.tagId});

  final String noteId;
  final String tagId;

  factory NoteTag.fromMap(Map<String, Object?> map) {
    return NoteTag(
      noteId: map['note_id'] as String,
      tagId: map['tag_id'] as String,
    );
  }

  Map<String, Object?> toMap() {
    return <String, Object?>{
      'note_id': noteId,
      'tag_id': tagId,
    };
  }
}
