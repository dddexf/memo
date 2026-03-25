import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/infrastructure_providers.dart';
import '../../domain/notebook.dart';

final notebooksControllerProvider =
    AsyncNotifierProvider<NotebooksController, List<Notebook>>(
  NotebooksController.new,
);

class NotebooksController extends AsyncNotifier<List<Notebook>> {
  StreamSubscription<List<Notebook>>? _subscription;

  @override
  Future<List<Notebook>> build() async {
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

    final repository = ref.watch(notebookRepositoryProvider);
    final initial = await repository.listNotebooks();
    _subscription = repository.watchNotebooks().listen(
      (notebooks) {
        state = AsyncData(notebooks);
      },
      onError: (Object error, StackTrace stackTrace) {
        state = AsyncError(error, stackTrace);
      },
    );
    return initial;
  }

  Future<Notebook> createNotebook(String name) {
    return ref.read(createNotebookUseCaseProvider).call(name);
  }
}
