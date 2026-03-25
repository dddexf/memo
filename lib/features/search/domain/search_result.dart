import '../../notes/domain/note.dart';

class SearchResult {
  const SearchResult({
    required this.note,
    required this.notebookName,
    required this.tagNames,
    required this.snippet,
  });

  final Note note;
  final String? notebookName;
  final List<String> tagNames;
  final String snippet;
}
