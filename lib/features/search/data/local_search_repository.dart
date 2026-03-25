import '../../../core/utils/text_normalizer.dart';
import '../domain/search_repository.dart';
import '../domain/search_result.dart';
import 'search_local_data_source.dart';

class LocalSearchRepository implements SearchRepository {
  LocalSearchRepository(this._localDataSource);

  final SearchLocalDataSource _localDataSource;

  @override
  Future<List<SearchResult>> searchNotes(String query) {
    return _localDataSource.searchNotes(TextNormalizer.normalize(query));
  }
}
