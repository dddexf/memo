import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/app_database.dart';
import '../../core/logging/app_logger.dart';
import '../../core/sync/local_sync_queue_repository.dart';
import '../../core/sync/sync_coordinator.dart';
import '../../core/sync/sync_port.dart';
import '../../core/sync/sync_queue_repository.dart';
import '../../core/utils/id_generator.dart';
import '../../features/notebooks/application/notebook_use_cases.dart';
import '../../features/notebooks/data/local_notebook_repository.dart';
import '../../features/notebooks/data/notebooks_local_data_source.dart';
import '../../features/notebooks/domain/notebook_repository.dart';
import '../../features/notes/application/note_use_cases.dart';
import '../../features/notes/data/local_note_repository.dart';
import '../../features/notes/data/notes_local_data_source.dart';
import '../../features/notes/domain/note_repository.dart';
import '../../features/search/application/search_use_cases.dart';
import '../../features/search/data/local_search_repository.dart';
import '../../features/search/data/search_local_data_source.dart';
import '../../features/search/domain/search_repository.dart';
import '../../features/settings/data/local_settings_repository.dart';
import '../../features/settings/domain/settings_repository.dart';
import '../../features/tags/application/tag_use_cases.dart';
import '../../features/tags/data/local_tag_repository.dart';
import '../../features/tags/data/tags_local_data_source.dart';
import '../../features/tags/domain/tag_repository.dart';

final appLoggerProvider = Provider<AppLogger>((ref) => const AppLogger());

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();
  ref.onDispose(() => unawaited(database.close()));
  return database;
});

final idGeneratorProvider = Provider<IdGenerator>((ref) => const IdGenerator());

final syncQueueRepositoryProvider = Provider<SyncQueueRepository>(
  (ref) => LocalSyncQueueRepository(ref.watch(appDatabaseProvider)),
);

final syncPortProvider = Provider<SyncPort>((ref) => const NoopSyncPort());

final syncCoordinatorProvider = Provider<SyncCoordinator>(
  (ref) => SyncCoordinator(
    ref.watch(syncQueueRepositoryProvider),
    ref.watch(syncPortProvider),
    ref.watch(appLoggerProvider),
  ),
);

final notesLocalDataSourceProvider = Provider<NotesLocalDataSource>(
  (ref) => NotesLocalDataSource(ref.watch(appDatabaseProvider)),
);

final notebooksLocalDataSourceProvider = Provider<NotebooksLocalDataSource>(
  (ref) => NotebooksLocalDataSource(ref.watch(appDatabaseProvider)),
);

final tagsLocalDataSourceProvider = Provider<TagsLocalDataSource>(
  (ref) => TagsLocalDataSource(ref.watch(appDatabaseProvider)),
);

final searchLocalDataSourceProvider = Provider<SearchLocalDataSource>(
  (ref) => SearchLocalDataSource(ref.watch(appDatabaseProvider)),
);

final noteRepositoryProvider = Provider<NoteRepository>(
  (ref) => LocalNoteRepository(
    localDataSource: ref.watch(notesLocalDataSourceProvider),
    syncQueueRepository: ref.watch(syncQueueRepositoryProvider),
    idGenerator: ref.watch(idGeneratorProvider),
    logger: ref.watch(appLoggerProvider),
  ),
);

final notebookRepositoryProvider = Provider<NotebookRepository>(
  (ref) => LocalNotebookRepository(
    localDataSource: ref.watch(notebooksLocalDataSourceProvider),
    syncQueueRepository: ref.watch(syncQueueRepositoryProvider),
    idGenerator: ref.watch(idGeneratorProvider),
  ),
);

final tagRepositoryProvider = Provider<TagRepository>(
  (ref) => LocalTagRepository(
    localDataSource: ref.watch(tagsLocalDataSourceProvider),
    syncQueueRepository: ref.watch(syncQueueRepositoryProvider),
    idGenerator: ref.watch(idGeneratorProvider),
  ),
);

final searchRepositoryProvider = Provider<SearchRepository>(
  (ref) => LocalSearchRepository(ref.watch(searchLocalDataSourceProvider)),
);

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => LocalSettingsRepository(),
);

final createNoteUseCaseProvider = Provider<CreateNoteUseCase>(
  (ref) => CreateNoteUseCase(
    ref.watch(noteRepositoryProvider),
    ref.watch(notebookRepositoryProvider),
  ),
);

final updateNoteUseCaseProvider = Provider<UpdateNoteUseCase>(
  (ref) => UpdateNoteUseCase(ref.watch(noteRepositoryProvider)),
);

final deleteNoteToTrashUseCaseProvider = Provider<DeleteNoteToTrashUseCase>(
  (ref) => DeleteNoteToTrashUseCase(ref.watch(noteRepositoryProvider)),
);

final restoreNoteUseCaseProvider = Provider<RestoreNoteUseCase>(
  (ref) => RestoreNoteUseCase(ref.watch(noteRepositoryProvider)),
);

final togglePinUseCaseProvider = Provider<TogglePinUseCase>(
  (ref) => TogglePinUseCase(ref.watch(noteRepositoryProvider)),
);

final moveNoteToNotebookUseCaseProvider = Provider<MoveNoteToNotebookUseCase>(
  (ref) => MoveNoteToNotebookUseCase(ref.watch(noteRepositoryProvider)),
);

final createNotebookUseCaseProvider = Provider<CreateNotebookUseCase>(
  (ref) => CreateNotebookUseCase(ref.watch(notebookRepositoryProvider)),
);

final ensureDefaultNotebookUseCaseProvider =
    Provider<EnsureDefaultNotebookUseCase>(
  (ref) => EnsureDefaultNotebookUseCase(ref.watch(notebookRepositoryProvider)),
);

final bindTagsToNoteUseCaseProvider = Provider<BindTagsToNoteUseCase>(
  (ref) => BindTagsToNoteUseCase(ref.watch(tagRepositoryProvider)),
);

final searchNotesUseCaseProvider = Provider<SearchNotesUseCase>(
  (ref) => SearchNotesUseCase(ref.watch(searchRepositoryProvider)),
);

final appStartupProvider = FutureProvider<void>((ref) async {
  await ref.watch(ensureDefaultNotebookUseCaseProvider).call();
  await ref.watch(syncCoordinatorProvider).run();
});
