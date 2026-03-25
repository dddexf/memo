import 'search_result.dart';

abstract class SearchRepository {
  Future<List<SearchResult>> searchNotes(String query);
}
