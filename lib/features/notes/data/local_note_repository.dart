import 'dart:async';
import 'dart:convert';

import '../../../core/error/app_exception.dart';
import '../../../core/logging/app_logger.dart';
import '../../../core/sync/sync_queue_entry.dart';
import '../../../core/sync/sync_queue_repository.dart';
import '../../../core/utils/id_generator.dart';
import '../domain/note.dart';
import '../domain/note_repository.dart';
import 'notes_local_data_source.dart';

class LocalNoteRepository implements NoteRepository {
  LocalNoteRepository({
    required NotesLocalDataSource localDataSource,
    required SyncQueueRepository syncQueueRepository,
    required IdGenerator idGenerator,
    required AppLogger logger,
  })  : _localDataSource = localDataSource,
        _syncQueueRepository = syncQueueRepository,
        _idGenerator = idGenerator,
        _logger = logger;

  final NotesLocalDataSource _localDataSource;
  final SyncQueueRepository _syncQueueRepository;
  final IdGenerator _idGenerator;
  final AppLogger _logger;
  final StreamController<void> _changes = StreamController<void>.broadcast();

  @override
  Future<Note> createNote({
    String? notebookId,
    String title = '',
    String content = '',
  }) async {
    final now = DateTime.now();
    final note = Note(
      id: _idGenerator(),
      notebookId: notebookId,
      title: title,
      content: content,
      isPinned: false,
      status: NoteStatus.active,
      createdAt: now,
      updatedAt: now,
      deletedAt: null,
      revision: 1,
      syncState: NoteSyncState.pending,
    );

    await _localDataSource.upsertNote(note);
    await _enqueueChange(note, 'upsert');
    _emit();
    return note;
  }

  @override
  Future<void> deleteNoteToTrash(String id) async {
    final note = await _requireNote(id);
    final updated = note.copyWith(
      status: NoteStatus.deleted,
      deletedAt: DateTime.now(),
      updatedAt: DateTime.now(),
      revision: note.revision + 1,
      syncState: NoteSyncState.pending,
    );
    await _localDataSource.upsertNote(updated);
    await _enqueueChange(updated, 'upsert');
    _emit();
  }

  @override
  Future<Note?> getNote(String id) {
    return _localDataSource.getNote(id);
  }

  @override
  Future<List<Note>> listDeletedNotes() {
    return _localDataSource.listNotes(status: NoteStatus.deleted);
  }

  @override
  Future<List<Note>> listNotes({String? notebookId}) {
    return _localDataSource.listNotes(
      status: NoteStatus.active,
      notebookId: notebookId,
    );
  }

  @override
  Future<void> moveToNotebook(String id, String? notebookId) async {
    final note = await _requireNote(id);
    final updated = note.copyWith(
      notebookId: notebookId,
      updatedAt: DateTime.now(),
      revision: note.revision + 1,
      syncState: NoteSyncState.pending,
    );
    await _localDataSource.upsertNote(updated);
    await _enqueueChange(updated, 'upsert');
    _emit();
  }

  @override
  Future<void> permanentlyDeleteNote(String id) async {
    await _localDataSource.deleteNotePermanently(id);
    await _syncQueueRepository.enqueue(
      SyncQueueEntry(
        id: null,
        entityType: 'note',
        entityId: id,
        action: 'delete',
        payload: jsonEncode(<String, Object?>{'id': id}),
        createdAt: DateTime.now(),
      ),
    );
    _emit();
  }

  @override
  Future<void> restoreNote(String id) async {
    final note = await _requireNote(id);
    final updated = note.copyWith(
      status: NoteStatus.active,
      deletedAt: null,
      updatedAt: DateTime.now(),
      revision: note.revision + 1,
      syncState: NoteSyncState.pending,
    );
    await _localDataSource.upsertNote(updated);
    await _enqueueChange(updated, 'upsert');
    _emit();
  }

  @override
  Future<void> togglePin(String id) async {
    final note = await _requireNote(id);
    final updated = note.copyWith(
      isPinned: !note.isPinned,
      updatedAt: DateTime.now(),
      revision: note.revision + 1,
      syncState: NoteSyncState.pending,
    );
    await _localDataSource.upsertNote(updated);
    await _enqueueChange(updated, 'upsert');
    _emit();
  }

  @override
  Future<void> updateNote(Note note) async {
    final updated = note.copyWith(
      updatedAt: DateTime.now(),
      revision: note.revision + 1,
      syncState: NoteSyncState.pending,
    );
    await _localDataSource.upsertNote(updated);
    await _enqueueChange(updated, 'upsert');
    _emit();
  }

  @override
  Stream<List<Note>> watchDeletedNotes() async* {
    yield await listDeletedNotes();
    yield* _changes.stream.asyncMap((_) => listDeletedNotes());
  }

  @override
  Stream<Note?> watchNote(String id) async* {
    yield await getNote(id);
    yield* _changes.stream.asyncMap((_) => getNote(id));
  }

  @override
  Stream<List<Note>> watchNotes({String? notebookId}) async* {
    yield await listNotes(notebookId: notebookId);
    yield* _changes.stream.asyncMap((_) => listNotes(notebookId: notebookId));
  }

  Future<void> _enqueueChange(Note note, String action) async {
    try {
      await _syncQueueRepository.enqueue(
        SyncQueueEntry(
          id: null,
          entityType: 'note',
          entityId: note.id,
          action: action,
          payload: jsonEncode(note.toMap()),
          createdAt: DateTime.now(),
        ),
      );
    } catch (error) {
      _logger.error('Failed to enqueue note change', error);
    }
  }

  void _emit() {
    if (!_changes.isClosed) {
      _changes.add(null);
    }
  }

  Future<Note> _requireNote(String id) async {
    final note = await _localDataSource.getNote(id);
    if (note == null) {
      throw AppException('Note $id not found');
    }
    return note;
  }
}
