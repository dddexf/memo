import 'dart:async';
import 'dart:convert';

import '../../../core/error/app_exception.dart';
import '../../../core/sync/sync_queue_entry.dart';
import '../../../core/sync/sync_queue_repository.dart';
import '../../../core/utils/id_generator.dart';
import '../domain/notebook.dart';
import '../domain/notebook_repository.dart';
import 'notebooks_local_data_source.dart';

class LocalNotebookRepository implements NotebookRepository {
  LocalNotebookRepository({
    required NotebooksLocalDataSource localDataSource,
    required SyncQueueRepository syncQueueRepository,
    required IdGenerator idGenerator,
  })  : _localDataSource = localDataSource,
        _syncQueueRepository = syncQueueRepository,
        _idGenerator = idGenerator;

  final NotebooksLocalDataSource _localDataSource;
  final SyncQueueRepository _syncQueueRepository;
  final IdGenerator _idGenerator;
  final StreamController<void> _changes = StreamController<void>.broadcast();

  @override
  Future<Notebook> createNotebook(String name) async {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      throw const AppException('Notebook name cannot be empty');
    }

    final now = DateTime.now();
    final notebook = Notebook(
      id: _idGenerator(),
      name: trimmedName,
      createdAt: now,
      updatedAt: now,
    );
    await _localDataSource.upsertNotebook(notebook);
    await _syncQueueRepository.enqueue(
      SyncQueueEntry(
        id: null,
        entityType: 'notebook',
        entityId: notebook.id,
        action: 'upsert',
        payload: jsonEncode(notebook.toMap()),
        createdAt: now,
      ),
    );
    _emit();
    return notebook;
  }

  @override
  Future<Notebook> ensureDefaultNotebook() async {
    final inbox = await _localDataSource.findByName('Inbox');
    if (inbox != null) {
      return inbox;
    }
    return createNotebook('Inbox');
  }

  @override
  Future<Notebook?> getNotebook(String id) {
    return _localDataSource.getNotebook(id);
  }

  @override
  Future<List<Notebook>> listNotebooks() {
    return _localDataSource.listNotebooks();
  }

  @override
  Stream<List<Notebook>> watchNotebooks() async* {
    yield await listNotebooks();
    yield* _changes.stream.asyncMap((_) => listNotebooks());
  }

  void _emit() {
    if (!_changes.isClosed) {
      _changes.add(null);
    }
  }
}
