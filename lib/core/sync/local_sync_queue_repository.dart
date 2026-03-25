import '../database/app_database.dart';
import 'sync_queue_entry.dart';
import 'sync_queue_repository.dart';

class LocalSyncQueueRepository implements SyncQueueRepository {
  LocalSyncQueueRepository(this._database);

  final AppDatabase _database;

  @override
  Future<void> enqueue(SyncQueueEntry entry) async {
    final db = await _database.database;
    await db.insert('sync_queue', entry.toMap()..remove('id'));
  }

  @override
  Future<void> markProcessed(List<int> ids) async {
    if (ids.isEmpty) {
      return;
    }

    final db = await _database.database;
    final placeholders = List<String>.filled(ids.length, '?').join(',');
    await db.rawUpdate(
      'UPDATE sync_queue SET processed_at = ? WHERE id IN ($placeholders)',
      <Object?>[
        DateTime.now().toUtc().toIso8601String(),
        ...ids,
      ],
    );
  }

  @override
  Future<List<SyncQueueEntry>> pendingEntries() async {
    final db = await _database.database;
    final rows = await db.query(
      'sync_queue',
      where: 'processed_at IS NULL',
      orderBy: 'created_at ASC',
    );
    return rows.map(SyncQueueEntry.fromMap).toList(growable: false);
  }
}
