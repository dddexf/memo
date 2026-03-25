import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/infrastructure_providers.dart';
import '../../domain/search_result.dart';

final searchQueryProvider = StateProvider<String>((ref) => '');

final searchControllerProvider =
    AsyncNotifierProvider<SearchController, List<SearchResult>>(
  SearchController.new,
);

class SearchController extends AsyncNotifier<List<SearchResult>> {
  @override
  Future<List<SearchResult>> build() async {
    final query = ref.watch(searchQueryProvider);
    if (query.trim().isEmpty) {
      return const <SearchResult>[];
    }
    return ref.watch(searchNotesUseCaseProvider).call(query);
  }

  void setQuery(String value) {
    ref.read(searchQueryProvider.notifier).state = value;
  }
}
