import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/infrastructure_providers.dart';
import '../../domain/note.dart';

final trashControllerProvider =
    AsyncNotifierProvider<TrashController, List<Note>>(TrashController.new);

class TrashController extends AsyncNotifier<List<Note>> {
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
    final initial = await repository.listDeletedNotes();
    _subscription = repository.watchDeletedNotes().listen(
      (notes) {
        state = AsyncData(notes);
      },
      onError: (Object error, StackTrace stackTrace) {
        state = AsyncError(error, stackTrace);
      },
    );
    return initial;
  }

  Future<void> restore(String id) {
    return ref.read(restoreNoteUseCaseProvider).call(id);
  }

  Future<void> deleteForever(String id) {
    return ref.read(noteRepositoryProvider).permanentlyDeleteNote(id);
  }
}
