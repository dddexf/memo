import 'dart:async';
import 'dart:convert';

import '../../../core/error/app_exception.dart';
import '../../../core/sync/sync_queue_entry.dart';
import '../../../core/sync/sync_queue_repository.dart';
import '../../../core/utils/id_generator.dart';
import '../domain/tag.dart';
import '../domain/tag_repository.dart';
import 'tags_local_data_source.dart';

class LocalTagRepository implements TagRepository {
  LocalTagRepository({
    required TagsLocalDataSource localDataSource,
    required SyncQueueRepository syncQueueRepository,
    required IdGenerator idGenerator,
  })  : _localDataSource = localDataSource,
        _syncQueueRepository = syncQueueRepository,
        _idGenerator = idGenerator;

  final TagsLocalDataSource _localDataSource;
  final SyncQueueRepository _syncQueueRepository;
  final IdGenerator _idGenerator;
  final StreamController<void> _changes = StreamController<void>.broadcast();

  @override
  Future<void> bindTagsToNote(String noteId, List<String> tagIds) async {
    final uniqueTagIds = tagIds.toSet().toList(growable: false);
    await _localDataSource.replaceTagsForNote(noteId, uniqueTagIds);
    await _syncQueueRepository.enqueue(
      SyncQueueEntry(
        id: null,
        entityType: 'note_tags',
        entityId: noteId,
        action: 'replace',
        payload: jsonEncode(<String, Object?>{
          'note_id': noteId,
          'tag_ids': uniqueTagIds,
        }),
        createdAt: DateTime.now(),
      ),
    );
    _emit();
  }

  @override
  Future<Tag> createTag(String name) async {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      throw const AppException('Tag name cannot be empty');
    }

    final existing = await _localDataSource.findByName(trimmedName);
    if (existing != null) {
      return existing;
    }

    final now = DateTime.now();
    final tag = Tag(
      id: _idGenerator(),
      name: trimmedName,
      createdAt: now,
      updatedAt: now,
    );
    await _localDataSource.upsertTag(tag);
    await _syncQueueRepository.enqueue(
      SyncQueueEntry(
        id: null,
        entityType: 'tag',
        entityId: tag.id,
        action: 'upsert',
        payload: jsonEncode(tag.toMap()),
        createdAt: now,
      ),
    );
    _emit();
    return tag;
  }

  @override
  Future<List<String>> listTagIdsForNote(String noteId) {
    return _localDataSource.listTagIdsForNote(noteId);
  }

  @override
  Future<List<Tag>> listTags() {
    return _localDataSource.listTags();
  }

  @override
  Future<List<Tag>> listTagsForNote(String noteId) {
    return _localDataSource.listTagsForNote(noteId);
  }

  @override
  Stream<List<Tag>> watchTags() async* {
    yield await listTags();
    yield* _changes.stream.asyncMap((_) => listTags());
  }

  void _emit() {
    if (!_changes.isClosed) {
      _changes.add(null);
    }
  }
}
