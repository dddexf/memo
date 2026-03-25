import '../logging/app_logger.dart';
import 'sync_port.dart';
import 'sync_queue_repository.dart';

class SyncCoordinator {
  SyncCoordinator(this._queueRepository, this._syncPort, this._logger);

  final SyncQueueRepository _queueRepository;
  final SyncPort _syncPort;
  final AppLogger _logger;

  Future<void> run() async {
    final entries = await _queueRepository.pendingEntries();
    if (entries.isEmpty) {
      return;
    }

    _logger.info('Pushing ${entries.length} local changes to sync port.');
    await _syncPort.pushChanges(entries);
    final ids = entries.map((entry) => entry.id).whereType<int>().toList();
    await _queueRepository.markProcessed(ids);
  }
}
