import '../../../core/utils/date_time_codec.dart';

class Notebook {
  const Notebook({
    required this.id,
    required this.name,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory Notebook.fromMap(Map<String, Object?> map) {
    return Notebook(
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

  Notebook copyWith({String? name, DateTime? createdAt, DateTime? updatedAt}) {
    return Notebook(
      id: id,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
