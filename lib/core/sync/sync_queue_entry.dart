import '../utils/date_time_codec.dart';

class SyncQueueEntry {
  const SyncQueueEntry({
    required this.id,
    required this.entityType,
    required this.entityId,
    required this.action,
    required this.payload,
    required this.createdAt,
    this.processedAt,
  });

  final int? id;
  final String entityType;
  final String entityId;
  final String action;
  final String payload;
  final DateTime createdAt;
  final DateTime? processedAt;

  factory SyncQueueEntry.fromMap(Map<String, Object?> map) {
    return SyncQueueEntry(
      id: map['id'] as int?,
      entityType: map['entity_type'] as String,
      entityId: map['entity_id'] as String,
      action: map['action'] as String,
      payload: map['payload'] as String,
      createdAt: DateTimeCodec.decode(map['created_at'] as String),
      processedAt: map['processed_at'] == null
          ? null
          : DateTimeCodec.decode(map['processed_at'] as String),
    );
  }

  Map<String, Object?> toMap() {
    return <String, Object?>{
      'id': id,
      'entity_type': entityType,
      'entity_id': entityId,
      'action': action,
      'payload': payload,
      'created_at': DateTimeCodec.encode(createdAt),
      'processed_at': processedAt == null ? null : DateTimeCodec.encode(processedAt!),
    };
  }
}
