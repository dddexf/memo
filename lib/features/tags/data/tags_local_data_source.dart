import 'package:sqflite/sqflite.dart';

import '../../../core/database/app_database.dart';
import '../domain/tag.dart';

class TagsLocalDataSource {
  TagsLocalDataSource(this._database);

  final AppDatabase _database;

  Future<List<Tag>> listTags() async {
    final db = await _database.database;
    final rows = await db.query('tags', orderBy: 'name COLLATE NOCASE ASC');
    return rows.map(Tag.fromMap).toList(growable: false);
  }

  Future<Tag?> findByName(String name) async {
    final db = await _database.database;
    final rows = await db.query(
      'tags',
      where: 'LOWER(name) = ?',
      whereArgs: <Object?>[name.toLowerCase()],
      limit: 1,
    );
    if (rows.isEmpty) {
      return null;
    }
    return Tag.fromMap(rows.first);
  }

  Future<void> upsertTag(Tag tag) async {
    final db = await _database.database;
    await db.insert(
      'tags',
      tag.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Tag>> listTagsForNote(String noteId) async {
    final db = await _database.database;
    final rows = await db.rawQuery(
      '''
      SELECT tags.*
      FROM tags
      INNER JOIN note_tags ON note_tags.tag_id = tags.id
      WHERE note_tags.note_id = ?
      ORDER BY tags.name COLLATE NOCASE ASC
      ''',
      <Object?>[noteId],
    );
    return rows.map(Tag.fromMap).toList(growable: false);
  }

  Future<List<String>> listTagIdsForNote(String noteId) async {
    final db = await _database.database;
    final rows = await db.query(
      'note_tags',
      columns: <String>['tag_id'],
      where: 'note_id = ?',
      whereArgs: <Object?>[noteId],
    );
    return rows
        .map((row) => row['tag_id'] as String)
        .toList(growable: false);
  }

  Future<void> replaceTagsForNote(String noteId, List<String> tagIds) async {
    final db = await _database.database;
    await db.transaction((txn) async {
      await txn.delete(
        'note_tags',
        where: 'note_id = ?',
        whereArgs: <Object?>[noteId],
      );
      final batch = txn.batch();
      for (final tagId in tagIds.toSet()) {
        batch.insert(
          'note_tags',
          <String, Object?>{'note_id': noteId, 'tag_id': tagId},
        );
      }
      await batch.commit(noResult: true);
    });
  }
}
