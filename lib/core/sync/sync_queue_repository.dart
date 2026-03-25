import 'sync_queue_entry.dart';

abstract class SyncQueueRepository {
  Future<void> enqueue(SyncQueueEntry entry);
  Future<List<SyncQueueEntry>> pendingEntries();
  Future<void> markProcessed(List<int> ids);
}
