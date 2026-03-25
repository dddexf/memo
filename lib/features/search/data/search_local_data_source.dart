import '../../../core/database/app_database.dart';
import '../../notes/domain/note.dart';
import '../domain/search_result.dart';

class SearchLocalDataSource {
  SearchLocalDataSource(this._database);

  final AppDatabase _database;

  Future<List<SearchResult>> searchNotes(String normalizedQuery) async {
    if (normalizedQuery.isEmpty) {
      return const <SearchResult>[];
    }

    final db = await _database.database;
    final likeQuery = '%$normalizedQuery%';
    final rows = await db.rawQuery(
      '''
      SELECT notes.*, notebooks.name AS notebook_name
      FROM notes
      LEFT JOIN notebooks ON notebooks.id = notes.notebook_id
      WHERE notes.status = ?
        AND (
          LOWER(notes.title) LIKE ?
          OR LOWER(notes.content) LIKE ?
          OR EXISTS(
            SELECT 1
            FROM note_tags
            INNER JOIN tags ON tags.id = note_tags.tag_id
            WHERE note_tags.note_id = notes.id
              AND LOWER(tags.name) LIKE ?
          )
        )
      ORDER BY notes.is_pinned DESC, notes.updated_at DESC
      ''',
      <Object?>[
        NoteStatus.active.name,
        likeQuery,
        likeQuery,
        likeQuery,
      ],
    );

    if (rows.isEmpty) {
      return const <SearchResult>[];
    }

    final noteIds =
        rows.map((row) => row['id'] as String).toList(growable: false);
    final placeholders = List<String>.filled(noteIds.length, '?').join(',');
    final tagRows = await db.rawQuery(
      '''
      SELECT note_tags.note_id, tags.name
      FROM note_tags
      INNER JOIN tags ON tags.id = note_tags.tag_id
      WHERE note_tags.note_id IN ($placeholders)
      ORDER BY tags.name COLLATE NOCASE ASC
      ''',
      noteIds,
    );

    final tagsByNote = <String, List<String>>{};
    for (final row in tagRows) {
      final noteId = row['note_id'] as String;
      final tagNames = tagsByNote.putIfAbsent(noteId, () => <String>[]);
      tagNames.add(row['name'] as String);
    }

    return rows.map((row) {
      final note = Note.fromMap(row);
      return SearchResult(
        note: note,
        notebookName: row['notebook_name'] as String?,
        tagNames: tagsByNote[note.id] ?? const <String>[],
        snippet: _snippet(note.content, normalizedQuery),
      );
    }).toList(growable: false);
  }

  String _snippet(String content, String normalizedQuery) {
    final trimmed = content.trim();
    if (trimmed.isEmpty) {
      return 'No content';
    }

    final lowerContent = trimmed.toLowerCase();
    final index = lowerContent.indexOf(normalizedQuery);
    if (index < 0) {
      return trimmed.length <= 140
          ? trimmed
          : '${trimmed.substring(0, 140)}...';
    }

    final start = (index - 30).clamp(0, trimmed.length) as int;
    final end =
        (index + normalizedQuery.length + 60).clamp(0, trimmed.length) as int;
    final snippet = trimmed.substring(start, end);
    final prefix = start > 0 ? '...' : '';
    final suffix = end < trimmed.length ? '...' : '';
    return '$prefix$snippet$suffix';
  }
}
