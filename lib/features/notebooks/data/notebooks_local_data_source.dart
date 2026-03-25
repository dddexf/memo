import 'package:sqflite/sqflite.dart';

import '../../../core/database/app_database.dart';
import '../domain/notebook.dart';

class NotebooksLocalDataSource {
  NotebooksLocalDataSource(this._database);

  final AppDatabase _database;

  Future<List<Notebook>> listNotebooks() async {
    final db = await _database.database;
    final rows = await db.query('notebooks', orderBy: 'updated_at DESC');
    return rows.map(Notebook.fromMap).toList(growable: false);
  }

  Future<Notebook?> getNotebook(String id) async {
    final db = await _database.database;
    final rows = await db.query(
      'notebooks',
      where: 'id = ?',
      whereArgs: <Object?>[id],
      limit: 1,
    );
    if (rows.isEmpty) {
      return null;
    }
    return Notebook.fromMap(rows.first);
  }

  Future<Notebook?> findByName(String name) async {
    final db = await _database.database;
    final rows = await db.query(
      'notebooks',
      where: 'LOWER(name) = ?',
      whereArgs: <Object?>[name.toLowerCase()],
      limit: 1,
    );
    if (rows.isEmpty) {
      return null;
    }
    return Notebook.fromMap(rows.first);
  }

  Future<void> upsertNotebook(Notebook notebook) async {
    final db = await _database.database;
    await db.insert(
      'notebooks',
      notebook.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}
