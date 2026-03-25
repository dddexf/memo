import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/infrastructure_providers.dart';
import '../../domain/note.dart';

final selectedNotebookIdProvider = StateProvider<String?>((ref) => null);

final notesControllerProvider =
    AsyncNotifierProvider<NotesController, List<Note>>(NotesController.new);

class NotesController extends AsyncNotifier<List<Note>> {
  StreamSubscription<List<Note>>? _subscription;

  @override
  Future<List<Note>> build() async {
    final previousSubscription = _subscription;
    if (previousSubscription != null) {
      await previousSubscription.cancel();
    }
    ref.onDispose(() {
      final subscription = _subscription;
      if (subscription != null) {
        unawaited(subscription.cancel());
      }
    });

    final repository = ref.watch(noteRepositoryProvider);
    final selectedNotebookId = ref.watch(selectedNotebookIdProvider);
    final initial = await repository.listNotes(notebookId: selectedNotebookId);
    _subscription = repository.watchNotes(notebookId: selectedNotebookId).listen(
      (notes) {
        state = AsyncData(notes);
      },
      onError: (Object error, StackTrace stackTrace) {
        state = AsyncError(error, stackTrace);
      },
    );
    return initial;
  }

  Future<Note> createNote() {
    return ref.read(createNoteUseCaseProvider).call(
          notebookId: ref.read(selectedNotebookIdProvider),
        );
  }

  Future<void> deleteToTrash(String id) {
    return ref.read(deleteNoteToTrashUseCaseProvider).call(id);
  }

  Future<void> togglePin(String id) {
    return ref.read(togglePinUseCaseProvider).call(id);
  }

  void selectNotebook(String? notebookId) {
    ref.read(selectedNotebookIdProvider.notifier).state = notebookId;
  }
}
