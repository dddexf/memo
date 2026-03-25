import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:memo_app/core/database/app_database.dart';
import 'package:memo_app/core/logging/app_logger.dart';
import 'package:memo_app/core/sync/local_sync_queue_repository.dart';
import 'package:memo_app/core/utils/id_generator.dart';
import 'package:memo_app/features/notebooks/data/local_notebook_repository.dart';
import 'package:memo_app/features/notebooks/data/notebooks_local_data_source.dart';
import 'package:memo_app/features/notes/data/local_note_repository.dart';
import 'package:memo_app/features/notes/data/notes_local_data_source.dart';
import 'package:memo_app/features/search/data/local_search_repository.dart';
import 'package:memo_app/features/search/data/search_local_data_source.dart';
import 'package:memo_app/features/tags/data/local_tag_repository.dart';
import 'package:memo_app/features/tags/data/tags_local_data_source.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  late Directory tempDir;
  late AppDatabase database;
  late LocalSyncQueueRepository syncQueueRepository;
  late LocalNoteRepository noteRepository;
  late LocalNotebookRepository notebookRepository;
  late LocalTagRepository tagRepository;
  late LocalSearchRepository searchRepository;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('memo_app_test');
    database = AppDatabase(overridePath: p.join(tempDir.path, 'memo.db'));
    syncQueueRepository = LocalSyncQueueRepository(database);

    noteRepository = LocalNoteRepository(
      localDataSource: NotesLocalDataSource(database),
      syncQueueRepository: syncQueueRepository,
      idGenerator: const IdGenerator(),
      logger: const AppLogger(),
    );
    notebookRepository = LocalNotebookRepository(
      localDataSource: NotebooksLocalDataSource(database),
      syncQueueRepository: syncQueueRepository,
      idGenerator: const IdGenerator(),
    );
    tagRepository = LocalTagRepository(
      localDataSource: TagsLocalDataSource(database),
      syncQueueRepository: syncQueueRepository,
      idGenerator: const IdGenerator(),
    );
    searchRepository = LocalSearchRepository(SearchLocalDataSource(database));
  });

  tearDown(() async {
    await database.close();
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('creates notes, moves them to trash, restores, and deletes forever', () async {
    final inbox = await notebookRepository.ensureDefaultNotebook();
    final note = await noteRepository.createNote(notebookId: inbox.id);

    expect((await noteRepository.listNotes()).single.id, note.id);

    await noteRepository.deleteNoteToTrash(note.id);
    expect(await noteRepository.listNotes(), isEmpty);
    expect((await noteRepository.listDeletedNotes()).single.id, note.id);

    await noteRepository.restoreNote(note.id);
    expect((await noteRepository.listNotes()).single.status.name, 'active');

    await noteRepository.permanentlyDeleteNote(note.id);
    expect(await noteRepository.listNotes(), isEmpty);
    expect(await noteRepository.listDeletedNotes(), isEmpty);
  });

  test('sorts pinned notes first and finds notes via local search', () async {
    final notebook = await notebookRepository.createNotebook('Work');
    final first = await noteRepository.createNote(
      notebookId: notebook.id,
      title: 'Daily notes',
      content: 'This is a warm up memo',
    );
    final second = await noteRepository.createNote(
      notebookId: notebook.id,
      title: 'Project plan',
      content: 'Roadmap for flutter memo app',
    );
    await noteRepository.togglePin(second.id);

    final ordered = await noteRepository.listNotes(notebookId: notebook.id);
    expect(ordered.first.id, second.id);
    expect(ordered.last.id, first.id);

    final tag = await tagRepository.createTag('architecture');
    await tagRepository.bindTagsToNote(second.id, <String>[tag.id]);
    final results = await searchRepository.searchNotes('memo app');
    final tagResults = await searchRepository.searchNotes('architecture');

    expect(results, hasLength(1));
    expect(results.single.note.id, second.id);
    expect(results.single.notebookName, 'Work');
    expect(results.single.tagNames, contains('architecture'));
    expect(tagResults, hasLength(1));
    expect(tagResults.single.note.id, second.id);
  });

  test('ensures a dedicated inbox notebook exists', () async {
    await notebookRepository.createNotebook('Work');

    final inbox = await notebookRepository.ensureDefaultNotebook();
    final notebooks = await notebookRepository.listNotebooks();

    expect(inbox.name, 'Inbox');
    expect(
      notebooks.where((notebook) => notebook.name == 'Inbox'),
      hasLength(1),
    );
  });
}
