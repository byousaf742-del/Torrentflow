import 'dart:async';
import 'dart:isolate';

import 'package:flutter/foundation.dart';

import 'native_torrent_engine.dart';

/// Runs the native libtorrent engine in a separate Dart isolate.
class TorrentEngineWorker {
  Isolate? _isolate;
  ReceivePort? _receivePort;
  SendPort? _workerSendPort;

  final Map<int, Completer<Map<String, dynamic>>> _pendingRequests = {};

  Completer<void>? _readyCompleter;

  int _nextRequestId = 0;
  int? _libtorrentVersion;
  bool _disposed = false;

  int? get libtorrentVersion => _libtorrentVersion;

  bool get isInitialized => _workerSendPort != null && !_disposed;

  /// Starts the worker isolate and waits until the native library is ready.
  Future<void> initialize() async {
    if (isInitialized) return;

    if (_readyCompleter != null) {
      return _readyCompleter!.future;
    }

    _disposed = false;
    _readyCompleter = Completer<void>();

    _receivePort = ReceivePort();
    _receivePort!.listen(_handleMessage);

    try {
      _isolate = await Isolate.spawn<SendPort>(
        _torrentEngineWorkerEntry,
        _receivePort!.sendPort,
        debugName: 'TorrentFlowEngineWorker',
      );

      await _readyCompleter!.future.timeout(
        const Duration(seconds: 20),
        onTimeout: () {
          throw TimeoutException(
            'Torrent engine worker initialization timed out.',
          );
        },
      );
    } catch (_) {
      await dispose();
      rethrow;
    }
  }

  /// Starts the native libtorrent session.
  Future<void> startSession() async {
    await _sendRequest('start');
  }

  /// Stops the native libtorrent session.
  Future<void> stopSession() async {
    await _sendRequest('stop');
  }

  /// Checks whether the native session is running.
  Future<bool> getSessionStatus() async {
    final response = await _sendRequest('status');
    return response['running'] as bool;
  }

  /// Adds a magnet link to the native session.
  /// Returns the internal TorrentFlow torrent ID.
  Future<int> addMagnet({
    required String magnetLink,
    required String savePath,
  }) async {
    final response = await _sendRequest(
      'addMagnet',
      arguments: {'magnetLink': magnetLink, 'savePath': savePath},
    );

    return response['torrentId'] as int;
  }

  /// Retrieves information and progress for a torrent.
  Future<Map<String, dynamic>> getTorrentInfo(int torrentId) async {
    final response = await _sendRequest(
      'getTorrentInfo',
      arguments: {'torrentId': torrentId},
    );

    return Map<String, dynamic>.from(response['torrentInfo'] as Map);
  }

  /// Pauses an individual torrent.
  Future<void> pauseTorrent(int torrentId) async {
    await _sendRequest('pauseTorrent', arguments: {'torrentId': torrentId});
  }

  /// Resumes an individual torrent.
  Future<void> resumeTorrent(int torrentId) async {
    await _sendRequest('resumeTorrent', arguments: {'torrentId': torrentId});
  }

  /// Removes a torrent but preserves its downloaded files.
  Future<void> removeTorrent(int torrentId) async {
    await _sendRequest('removeTorrent', arguments: {'torrentId': torrentId});
  }

  /// Removes a torrent and requests deletion of its downloaded files.
  Future<void> removeTorrentAndDeleteFiles(int torrentId) async {
    await _sendRequest(
      'removeTorrentAndDeleteFiles',
      arguments: {'torrentId': torrentId},
    );
  }

  /// Sends a command to the worker isolate and waits for its response.
  Future<Map<String, dynamic>> _sendRequest(
    String action, {
    Map<String, dynamic> arguments = const {},
  }) async {
    final sendPort = _workerSendPort;

    if (sendPort == null || _disposed) {
      throw StateError('Torrent engine worker is not initialized.');
    }

    final requestId = ++_nextRequestId;
    final completer = Completer<Map<String, dynamic>>();

    _pendingRequests[requestId] = completer;

    sendPort.send({'id': requestId, 'action': action, ...arguments});

    try {
      return await completer.future.timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          throw TimeoutException('Torrent engine operation timed out: $action');
        },
      );
    } finally {
      _pendingRequests.remove(requestId);
    }
  }

  void _handleMessage(dynamic message) {
    if (message is! Map) return;

    final type = message['type'];

    if (type == 'ready') {
      _workerSendPort = message['sendPort'] as SendPort;
      _libtorrentVersion = message['version'] as int;

      if (!(_readyCompleter?.isCompleted ?? true)) {
        _readyCompleter!.complete();
      }

      return;
    }

    if (type == 'initialization_error') {
      final error =
          message['error']?.toString() ??
          'Unknown worker initialization error.';

      if (!(_readyCompleter?.isCompleted ?? true)) {
        _readyCompleter!.completeError(Exception(error));
      }

      return;
    }

    if (type == 'response') {
      debugPrint('TorrentFlow Worker Response: $message');

      final requestId = message['id'] as int?;

      if (requestId == null) return;

      final completer = _pendingRequests[requestId];

      if (completer == null || completer.isCompleted) return;

      if (message['success'] == true) {
        completer.complete(Map<String, dynamic>.from(message));
      } else {
        completer.completeError(
          Exception(message['error'] ?? 'Native engine operation failed.'),
        );
      }
    }
  }

  /// Stops the native session and releases the worker resources.
  Future<void> dispose() async {
    if (_disposed) return;

    if (_workerSendPort != null) {
      try {
        await _sendRequest('shutdown').timeout(const Duration(seconds: 10));
      } catch (_) {
        // Continue cleanup even if the worker does not respond.
      }
    }

    _disposed = true;

    for (final completer in _pendingRequests.values) {
      if (!completer.isCompleted) {
        completer.completeError(
          StateError('Torrent engine worker was disposed.'),
        );
      }
    }

    _pendingRequests.clear();

    _isolate?.kill(priority: Isolate.immediate);
    _isolate = null;

    _receivePort?.close();
    _receivePort = null;

    _workerSendPort = null;
    _readyCompleter = null;
    _libtorrentVersion = null;
  }
}

/// Entry point for the background isolate.
/// This must be a top-level function.
void _torrentEngineWorkerEntry(SendPort mainSendPort) {
  final commandPort = ReceivePort();

  try {
    final engine = NativeTorrentEngine();

    mainSendPort.send({
      'type': 'ready',
      'sendPort': commandPort.sendPort,
      'version': engine.getLibtorrentVersion(),
    });

    commandPort.listen((dynamic message) {
      if (message is! Map) return;

      final requestId = message['id'] as int?;
      final action = message['action'] as String?;

      if (requestId == null || action == null) return;

      try {
        switch (action) {
          case 'start':
            engine.startSession();

            mainSendPort.send({
              'type': 'response',
              'id': requestId,
              'success': true,
              'message': 'Native session started.',
            });
            break;

          case 'stop':
            engine.stopSession();

            mainSendPort.send({
              'type': 'response',
              'id': requestId,
              'success': true,
              'message': 'Native session stopped.',
            });
            break;

          case 'status':
            mainSendPort.send({
              'type': 'response',
              'id': requestId,
              'success': true,
              'running': engine.isSessionRunning,
            });
            break;

          case 'addMagnet':
            final magnetLink = message['magnetLink'] as String;
            final savePath = message['savePath'] as String;

            final torrentId = engine.addMagnet(magnetLink, savePath);

            mainSendPort.send({
              'type': 'response',
              'id': requestId,
              'success': true,
              'torrentId': torrentId,
              'message': 'Magnet link added successfully.',
            });
            break;

          case 'getTorrentInfo':
            final torrentId = message['torrentId'] as int;

            final torrentInfo = engine.getTorrentInfo(torrentId);

            mainSendPort.send({
              'type': 'response',
              'id': requestId,
              'success': true,
              'torrentInfo': torrentInfo,
            });
            break;

          case 'pauseTorrent':
            final pauseTorrentId = message['torrentId'] as int;

            engine.pauseTorrent(pauseTorrentId);

            mainSendPort.send({
              'type': 'response',
              'id': requestId,
              'success': true,
              'message': 'Torrent paused.',
            });
            break;

          case 'resumeTorrent':
            final resumeTorrentId = message['torrentId'] as int;

            engine.resumeTorrent(resumeTorrentId);

            mainSendPort.send({
              'type': 'response',
              'id': requestId,
              'success': true,
              'message': 'Torrent resumed.',
            });
            break;

          case 'removeTorrent':
            final removeTorrentId = message['torrentId'] as int;

            engine.removeTorrent(removeTorrentId);

            mainSendPort.send({
              'type': 'response',
              'id': requestId,
              'success': true,
              'message': 'Torrent removed. Downloaded files were preserved.',
            });
            break;

          case 'removeTorrentAndDeleteFiles':
            final deleteTorrentId = message['torrentId'] as int;

            engine.removeTorrentAndDeleteFiles(deleteTorrentId);

            mainSendPort.send({
              'type': 'response',
              'id': requestId,
              'success': true,
              'message': 'Torrent removal and file deletion requested.',
            });
            break;

          case 'shutdown':
            engine.stopSession();

            mainSendPort.send({
              'type': 'response',
              'id': requestId,
              'success': true,
              'message': 'Worker shut down.',
            });

            commandPort.close();
            break;

          default:
            throw ArgumentError('Unknown engine action: $action');
        }
      } catch (error) {
        mainSendPort.send({
          'type': 'response',
          'id': requestId,
          'success': false,
          'error': error.toString(),
        });
      }
    });
  } catch (error) {
    mainSendPort.send({
      'type': 'initialization_error',
      'error': error.toString(),
    });

    commandPort.close();
  }
}
