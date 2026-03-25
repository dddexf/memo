import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/infrastructure_providers.dart';
import '../../domain/tag.dart';

final tagsControllerProvider =
    AsyncNotifierProvider<TagsController, List<Tag>>(TagsController.new);

class TagsController extends AsyncNotifier<List<Tag>> {
  StreamSubscription<List<Tag>>? _subscription;

  @override
  Future<List<Tag>> build() async {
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

    final repository = ref.watch(tagRepositoryProvider);
    final initial = await repository.listTags();
    _subscription = repository.watchTags().listen(
      (tags) {
        state = AsyncData(tags);
      },
      onError: (Object error, StackTrace stackTrace) {
        state = AsyncError(error, stackTrace);
      },
    );
    return initial;
  }

  Future<Tag> createTag(String name) {
    return ref.read(tagRepositoryProvider).createTag(name);
  }
}
