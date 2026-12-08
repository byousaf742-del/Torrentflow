import 'dart:async';
import 'package:drift/drift.dart';
import '../database/app_database.dart';
import 'torrent_engine_worker.dart';
import 'dart:io';
import '../storage/download_storage_service.dart';

class TorrentManagementService {
  TorrentManagementService({
    required AppDatabase database,
    required TorrentEngineWorker worker,
  }) : _database = database,
       _worker = worker,
       _storageService = DownloadStorageService(database: database);

  final AppDatabase _database;
  final TorrentEngineWorker _worker;
  final DownloadStorageService _storageService;
  final Set<int> _publishingTorrentIds = {};

  // Maps permanent SQLite IDs to temporary native libtorrent IDs.
  final Map<int, int> _nativeTorrentIds = {};

  // Prevents multiple simultaneous refreshes of the same torrent.
  final Set<int> _refreshingTorrentIds = {};

  Future<void>? _initializationFuture;
  Timer? _refreshTimer;

  bool _isDisposed = false;

  /// Initializes the native engine and restores saved torrents.
  Future<void> initialize() {
    if (_isDisposed) {
      throw StateError('TorrentManagementService has been disposed.');
    }

    final existingFuture = _initializationFuture;

    if (existingFuture != null) {
      return existingFuture;
    }

    final future = _initialize();
    _initializationFuture = future;

    return future.catchError((Object error, StackTrace stackTrace) {
      _initializationFuture = null;
      Error.throwWithStackTrace(error, stackTrace);
    });
  }

  Future<void> _initialize() async {
    await _worker.initialize();

    if (!await _worker.getSessionStatus()) {
      await _worker.startSession();
    }

    await restoreSavedTorrents();

    _startRefreshTimer();
  }

  /// Starts automatic torrent information updates every second.
  void _startRefreshTimer() {
    if (_isDisposed || _refreshTimer != null) return;

    _refreshTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      unawaited(_refreshAllTorrents());
    });
  }

  /// Refreshes all active torrents without overlapping requests.
  Future<void> _refreshAllTorrents() async {
    if (_isDisposed) return;

    final databaseIds = _nativeTorrentIds.keys.toList();

    for (final databaseId in databaseIds) {
      if (_isDisposed) return;

      try {
        await _refreshTorrent(databaseId);
      } catch (_) {
        // A temporary native error should not stop other torrents
        // from being refreshed.
      }
    }
  }

  /// Watches all torrent records stored in SQLite.
  Stream<List<Torrent>> watchTorrents() {
    return _database.watchAllTorrents();
  }

  /// Retrieves all saved torrent records.
  Future<List<Torrent>> getTorrents() {
    return _database.getAllTorrents();
  }

  /// Adds a magnet link to libtorrent and saves its information in SQLite.
  Future<Torrent> addMagnet({
    required String magnetLink,
    required String downloadPath,
  }) async {
    await initialize();

    final infoHash = _extractInfoHash(magnetLink);

    if (infoHash == null) {
      throw ArgumentError(
        'The magnet link does not contain a valid BitTorrent info hash.',
      );
    }

    final existingTorrent = await _getTorrentByInfoHash(infoHash);

    if (existingTorrent != null &&
        _nativeTorrentIds.containsKey(existingTorrent.id)) {
      return existingTorrent;
    }

    final nativeTorrentId = await _worker.addMagnet(
      magnetLink: magnetLink,
      savePath: downloadPath,
    );

    try {
      await _database.saveTorrent(
        TorrentsCompanion.insert(
          infoHash: infoHash,
          name: existingTorrent?.name ?? 'Fetching metadata...',
          magnetLink: Value(magnetLink),
          downloadPath: downloadPath,
          totalSize: Value(existingTorrent?.totalSize ?? 0),
          progress: Value(existingTorrent?.progress ?? 0.0),
          status: const Value('downloading_metadata'),
          addedAt: Value(existingTorrent?.addedAt ?? DateTime.now()),
          completedAt: Value(existingTorrent?.completedAt),
        ),
      );

      final savedTorrent = await _getTorrentByInfoHash(infoHash);

      if (savedTorrent == null) {
        throw StateError('Torrent record could not be retrieved after saving.');
      }

      _nativeTorrentIds[savedTorrent.id] = nativeTorrentId;

      return savedTorrent;
    } catch (_) {
      await _worker.removeTorrent(nativeTorrentId);
      rethrow;
    }
  }

  /// Re-adds saved magnet links to the active native session.
  /// Re-adds saved magnet links to the active native session.
  /// Re-adds saved magnet links to the active native session.
  Future<void> restoreSavedTorrents() async {
    final savedTorrents = await _database.getAllTorrents();

    for (final torrent in savedTorrents) {
      if (_nativeTorrentIds.containsKey(torrent.id)) {
        continue;
      }

      final magnetLink = torrent.magnetLink;

      if (magnetLink == null || magnetLink.isEmpty) {
        continue;
      }

      try {
        final nativeTorrentId = await _worker.addMagnet(
          magnetLink: magnetLink,
          savePath: torrent.downloadPath,
        );

        _nativeTorrentIds[torrent.id] = nativeTorrentId;

        // Restore the previous user-selected pause state.
        if (torrent.status.toLowerCase() == 'paused') {
          await _worker.pauseTorrent(nativeTorrentId);
        }
      } catch (_) {
        await _updateTorrent(torrent.id, status: 'restore_failed');
        continue;
      }

      // Refresh is separate from native restoration.
      // A failed file-publication attempt must not be mistaken
      // for failure to add the torrent to the native engine.
      try {
        await _refreshTorrent(torrent.id);
      } catch (_) {
        // The periodic refresh loop will retry later.
      }
    }
  }

  /// Retrieves live information from libtorrent and updates SQLite.
  Future<Torrent> refreshTorrent(int databaseTorrentId) async {
    await initialize();
    return _refreshTorrent(databaseTorrentId);
  }

  /// Internal refresh method. Does not call initialize again.
  Future<Torrent> _refreshTorrent(int databaseTorrentId) async {
    if (_isDisposed) {
      throw StateError('TorrentManagementService has been disposed.');
    }

    final nativeTorrentId = _nativeTorrentIds[databaseTorrentId];

    if (nativeTorrentId == null) {
      throw StateError('This torrent is not active in the native session.');
    }

    if (!_refreshingTorrentIds.add(databaseTorrentId)) {
      throw StateError('This torrent is already being refreshed.');
    }

    try {
      final info = await _worker.getTorrentInfo(nativeTorrentId);

      final progress = (info['progress'] as num?)?.toDouble() ?? 0.0;

      final totalSize = (info['total_size'] as num?)?.toInt() ?? 0;

      final downloadRate = (info['download_rate'] as num?)?.toInt() ?? 0;

      final uploadRate = (info['upload_rate'] as num?)?.toInt() ?? 0;

      final name = info['name'] as String? ?? 'Unknown torrent';

      final existingTorrent =
          await (_database.select(_database.torrents)
                ..where((torrent) => torrent.id.equals(databaseTorrentId)))
              .getSingleOrNull();

      final status = info['paused'] == true
          ? 'paused'
          : info['status'] as String? ?? 'unknown';

      await (_database.update(
        _database.torrents,
      )..where((torrent) => torrent.id.equals(databaseTorrentId))).write(
        TorrentsCompanion(
          name: Value(name),
          totalSize: Value(totalSize),
          progress: Value(progress),
          downloadRate: Value(downloadRate),
          uploadRate: Value(uploadRate),
          status: Value(status),
          completedAt: progress >= 1.0 && existingTorrent?.completedAt == null
              ? Value(DateTime.now())
              : const Value.absent(),
        ),
      );

      final updatedTorrent =
          await (_database.select(_database.torrents)
                ..where((torrent) => torrent.id.equals(databaseTorrentId)))
              .getSingleOrNull();

      if (updatedTorrent == null) {
        throw StateError('Torrent database record was not found.');
      }

      if (updatedTorrent.progress >= 1.0 && !updatedTorrent.isPublished) {
        await _publishCompletedTorrent(updatedTorrent);
      }

      return updatedTorrent;
    } finally {
      _refreshingTorrentIds.remove(databaseTorrentId);
    }
  }

  /// Pauses a torrent.
  Future<void> pauseTorrent(int databaseTorrentId) async {
    await initialize();

    final nativeTorrentId = _requireNativeId(databaseTorrentId);

    await _worker.pauseTorrent(nativeTorrentId);

    await _updateTorrent(databaseTorrentId, status: 'paused');
  }

  /// Resumes a torrent.
  Future<void> resumeTorrent(int databaseTorrentId) async {
    await initialize();

    final nativeTorrentId = _requireNativeId(databaseTorrentId);

    await _worker.resumeTorrent(nativeTorrentId);

    await _updateTorrent(databaseTorrentId, status: 'downloading');
  }

  /// Removes a torrent but preserves downloaded files.
  Future<void> removeTorrent(int databaseTorrentId) async {
    await initialize();

    final nativeTorrentId = _requireNativeId(databaseTorrentId);

    await _worker.removeTorrent(nativeTorrentId);

    _nativeTorrentIds.remove(databaseTorrentId);

    await (_database.delete(
      _database.torrents,
    )..where((torrent) => torrent.id.equals(databaseTorrentId))).go();
  }

  /// Removes a torrent and requests deletion of its downloaded files.
  Future<void> removeTorrentAndDeleteFiles(int databaseTorrentId) async {
    await initialize();

    final nativeTorrentId = _requireNativeId(databaseTorrentId);

    await _worker.removeTorrentAndDeleteFiles(nativeTorrentId);

    _nativeTorrentIds.remove(databaseTorrentId);

    await (_database.delete(
      _database.torrents,
    )..where((torrent) => torrent.id.equals(databaseTorrentId))).go();
  }

  Future<void> _publishCompletedTorrent(Torrent torrent) async {
    if (!_publishingTorrentIds.add(torrent.id)) {
      return;
    }

    try {
      // Libtorrent stores the torrent's files under a directory
      // named after the torrent inside its configured save path.
      final sourcePath =
          '${torrent.downloadPath}${Platform.pathSeparator}${torrent.name}';

      final sourceType = await FileSystemEntity.type(sourcePath);

      if (sourceType != FileSystemEntityType.directory &&
          sourceType != FileSystemEntityType.file) {
        throw StateError(
          'Completed torrent files were not found at: $sourcePath',
        );
      }

      // Copy files to the custom folder or the default Downloads folder.
      final copiedFiles = await _storageService.publishCompletedTorrent(
        sourcePath: sourcePath,
      );

      if (copiedFiles <= 0) {
        throw StateError('No completed torrent files were published.');
      }

      final customFolder = await _storageService.getCustomFolder();

      final publishedPath = customFolder ?? 'Download/TorrentFlow';

      // Mark as published only after Android confirms successful copying.
      await (_database.update(
        _database.torrents,
      )..where((t) => t.id.equals(torrent.id))).write(
        TorrentsCompanion(
          isPublished: const Value(true),
          publishedPath: Value(publishedPath),
        ),
      );
    } finally {
      _publishingTorrentIds.remove(torrent.id);
    }
  }

  int _requireNativeId(int databaseTorrentId) {
    final nativeTorrentId = _nativeTorrentIds[databaseTorrentId];

    if (nativeTorrentId == null) {
      throw StateError(
        'Torrent is not active in the native session. '
        'Try restoring saved torrents first.',
      );
    }

    return nativeTorrentId;
  }

  Future<Torrent?> _getTorrentByInfoHash(String infoHash) {
    return (_database.select(
      _database.torrents,
    )..where((torrent) => torrent.infoHash.equals(infoHash))).getSingleOrNull();
  }

  Future<void> _updateTorrent(
    int databaseTorrentId, {
    required String status,
  }) async {
    await (_database.update(_database.torrents)
          ..where((torrent) => torrent.id.equals(databaseTorrentId)))
        .write(TorrentsCompanion(status: Value(status)));
  }

  /// Extracts and normalizes the v1 BitTorrent info hash from a magnet URI.
  String? _extractInfoHash(String magnetLink) {
    try {
      final uri = Uri.parse(magnetLink);

      if (uri.scheme.toLowerCase() != 'magnet') {
        return null;
      }

      final topics = uri.queryParametersAll['xt'] ?? [];

      for (final topic in topics) {
        final match = RegExp(
          r'^urn:btih:([a-fA-F0-9]{40}|[a-zA-Z2-7]{32})$',
          caseSensitive: false,
        ).firstMatch(topic);

        if (match != null) {
          return match.group(1)!.toLowerCase();
        }
      }
    } catch (_) {
      return null;
    }

    return null;
  }

  /// Stops automatic updates and releases service resources.
  void dispose() {
    if (_isDisposed) return;

    _isDisposed = true;
    _refreshTimer?.cancel();
    _refreshTimer = null;
  }
}
