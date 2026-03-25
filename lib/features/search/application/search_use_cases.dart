import '../domain/search_repository.dart';
import '../domain/search_result.dart';

class SearchNotesUseCase {
  SearchNotesUseCase(this._repository);

  final SearchRepository _repository;

  Future<List<SearchResult>> call(String query) {
    return _repository.searchNotes(query);
  }
}
