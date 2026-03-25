import 'sync_queue_entry.dart';

abstract class SyncPort {
  Future<void> pushChanges(List<SyncQueueEntry> changes);
  Future<List<SyncQueueEntry>> pullChanges(String? cursor);
}

class NoopSyncPort implements SyncPort {
  const NoopSyncPort();

  @override
  Future<List<SyncQueueEntry>> pullChanges(String? cursor) async {
    return const <SyncQueueEntry>[];
  }

  @override
  Future<void> pushChanges(List<SyncQueueEntry> changes) async {}
}
