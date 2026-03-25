import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  AppDatabase({
    this.databaseName = 'memo_app.db',
    this.overridePath,
  });

  final String databaseName;
  final String? overridePath;

  Database? _database;
  Future<Database>? _opening;

  Future<Database> get database async {
    final existing = _database;
    if (existing != null) {
      return existing;
    }

    final pending = _opening;
    if (pending != null) {
      return pending;
    }

    _opening = _open();
    _database = await _opening!;
    _opening = null;
    return _database!;
  }

  Future<void> close() async {
    final db = _database;
    if (db == null) {
      return;
    }

    await db.close();
    _database = null;
  }

  Future<Database> _open() async {
    final databasePath = overridePath ??
        path.join(await getDatabasesPath(), databaseName);

    return openDatabase(
      databasePath,
      version: 1,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE notebooks(
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            created_at TEXT NOT NULL,
            updated_at TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE notes(
            id TEXT PRIMARY KEY,
            notebook_id TEXT,
            title TEXT NOT NULL,
            content TEXT NOT NULL,
            is_pinned INTEGER NOT NULL DEFAULT 0,
            status TEXT NOT NULL,
            created_at TEXT NOT NULL,
            updated_at TEXT NOT NULL,
            deleted_at TEXT,
            revision INTEGER NOT NULL,
            sync_state TEXT NOT NULL,
            FOREIGN KEY(notebook_id) REFERENCES notebooks(id) ON DELETE SET NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE tags(
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL UNIQUE COLLATE NOCASE,
            created_at TEXT NOT NULL,
            updated_at TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE note_tags(
            note_id TEXT NOT NULL,
            tag_id TEXT NOT NULL,
            PRIMARY KEY(note_id, tag_id),
            FOREIGN KEY(note_id) REFERENCES notes(id) ON DELETE CASCADE,
            FOREIGN KEY(tag_id) REFERENCES tags(id) ON DELETE CASCADE
          )
        ''');
        await db.execute('''
          CREATE TABLE sync_queue(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            entity_type TEXT NOT NULL,
            entity_id TEXT NOT NULL,
            action TEXT NOT NULL,
            payload TEXT NOT NULL,
            created_at TEXT NOT NULL,
            processed_at TEXT
          )
        ''');
        await db.execute(
          'CREATE INDEX idx_notes_status_updated ON notes(status, is_pinned DESC, updated_at DESC)',
        );
        await db.execute(
          'CREATE INDEX idx_notes_notebook_status ON notes(notebook_id, status)',
        );
        await db.execute(
          'CREATE INDEX idx_note_tags_note ON note_tags(note_id)',
        );
      },
    );
  }
}
