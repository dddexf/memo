import 'package:sqflite/sqflite.dart';

import '../../../core/database/app_database.dart';
import '../domain/note.dart';

class NotesLocalDataSource {
  NotesLocalDataSource(this._database);

  final AppDatabase _database;

  Future<Note?> getNote(String id) async {
    final db = await _database.database;
    final rows = await db.query(
      'notes',
      where: 'id = ?',
      whereArgs: <Object?>[id],
      limit: 1,
    );
    if (rows.isEmpty) {
      return null;
    }
    return Note.fromMap(rows.first);
  }

  Future<List<Note>> listNotes({
    required NoteStatus status,
    String? notebookId,
  }) async {
    final db = await _database.database;
    final whereParts = <String>['status = ?'];
    final whereArgs = <Object?>[status.name];

    if (notebookId != null) {
      whereParts.add('notebook_id = ?');
      whereArgs.add(notebookId);
    }

    final rows = await db.query(
      'notes',
      where: whereParts.join(' AND '),
      whereArgs: whereArgs,
      orderBy: 'is_pinned DESC, updated_at DESC',
    );
    return rows.map(Note.fromMap).toList(growable: false);
  }

  Future<void> upsertNote(Note note) async {
    final db = await _database.database;
    await db.insert(
      'notes',
      note.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteNotePermanently(String id) async {
    final db = await _database.database;
    await db.delete('notes', where: 'id = ?', whereArgs: <Object?>[id]);
  }
}
