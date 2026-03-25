import '../../../core/utils/date_time_codec.dart';

enum NoteStatus { active, archived, deleted }

enum NoteSyncState { pending, synced, failed }

class Note {
  const Note({
    required this.id,
    required this.notebookId,
    required this.title,
    required this.content,
    required this.isPinned,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    required this.deletedAt,
    required this.revision,
    required this.syncState,
  });

  final String id;
  final String? notebookId;
  final String title;
  final String content;
  final bool isPinned;
  final NoteStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final int revision;
  final NoteSyncState syncState;

  static const Object _unset = Object();

  factory Note.fromMap(Map<String, Object?> map) {
    return Note(
      id: map['id'] as String,
      notebookId: map['notebook_id'] as String?,
      title: map['title'] as String? ?? '',
      content: map['content'] as String? ?? '',
      isPinned: (map['is_pinned'] as int? ?? 0) == 1,
      status: NoteStatus.values.byName(
        map['status'] as String? ?? NoteStatus.active.name,
      ),
      createdAt: DateTimeCodec.decode(map['created_at'] as String),
      updatedAt: DateTimeCodec.decode(map['updated_at'] as String),
      deletedAt: map['deleted_at'] == null
          ? null
          : DateTimeCodec.decode(map['deleted_at'] as String),
      revision: map['revision'] as int? ?? 1,
      syncState: NoteSyncState.values.byName(
        map['sync_state'] as String? ?? NoteSyncState.pending.name,
      ),
    );
  }

  Map<String, Object?> toMap() {
    return <String, Object?>{
      'id': id,
      'notebook_id': notebookId,
      'title': title,
      'content': content,
      'is_pinned': isPinned ? 1 : 0,
      'status': status.name,
      'created_at': DateTimeCodec.encode(createdAt),
      'updated_at': DateTimeCodec.encode(updatedAt),
      'deleted_at': deletedAt == null ? null : DateTimeCodec.encode(deletedAt!),
      'revision': revision,
      'sync_state': syncState.name,
    };
  }

  Note copyWith({
    Object? notebookId = _unset,
    String? title,
    String? content,
    bool? isPinned,
    NoteStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    Object? deletedAt = _unset,
    int? revision,
    NoteSyncState? syncState,
  }) {
    return Note(
      id: id,
      notebookId: identical(notebookId, _unset)
          ? this.notebookId
          : notebookId as String?,
      title: title ?? this.title,
      content: content ?? this.content,
      isPinned: isPinned ?? this.isPinned,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: identical(deletedAt, _unset)
          ? this.deletedAt
          : deletedAt as DateTime?,
      revision: revision ?? this.revision,
      syncState: syncState ?? this.syncState,
    );
  }
}
