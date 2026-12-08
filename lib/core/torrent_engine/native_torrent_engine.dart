import 'dart:convert';
import 'dart:ffi';

import 'package:ffi/ffi.dart';

class NativeTorrentEngine {
  late final DynamicLibrary _nativeLibrary;

  late final int Function() _getVersion;

  late final int Function(Pointer<Uint8>, int) _startSession;

  late final int Function() _isSessionRunning;

  late final int Function(Pointer<Uint8>, int) _stopSession;

  // Add magnet link.
  late final int Function(
    Pointer<Utf8>,
    Pointer<Utf8>,
    Pointer<Int32>,
    Pointer<Uint8>,
    int,
  )
  _addMagnet;

  // Retrieve torrent information as JSON.
  late final int Function(int, Pointer<Uint8>, int, Pointer<Uint8>, int)
  _getTorrentInfo;

  // Pause an individual torrent.
  late final int Function(int, Pointer<Uint8>, int) _pauseTorrent;

  // Resume an individual torrent.
  late final int Function(int, Pointer<Uint8>, int) _resumeTorrent;

  // Remove an individual torrent.
  late final int Function(int, Pointer<Uint8>, int) _removeTorrent;

  // Remove a torrent and delete its downloaded files.
  late final int Function(int, Pointer<Uint8>, int)
  _removeTorrentAndDeleteFiles;

  NativeTorrentEngine() {
    _nativeLibrary = DynamicLibrary.open('libtorrentflow_native.so');

    _getVersion = _nativeLibrary
        .lookupFunction<Int32 Function(), int Function()>(
          'torrentflow_libtorrent_version',
        );

    _startSession = _nativeLibrary
        .lookupFunction<
          Int32 Function(Pointer<Uint8>, Int32),
          int Function(Pointer<Uint8>, int)
        >('torrentflow_session_start');

    _isSessionRunning = _nativeLibrary
        .lookupFunction<Int32 Function(), int Function()>(
          'torrentflow_session_is_running',
        );

    _stopSession = _nativeLibrary
        .lookupFunction<
          Int32 Function(Pointer<Uint8>, Int32),
          int Function(Pointer<Uint8>, int)
        >('torrentflow_session_stop');

    _addMagnet = _nativeLibrary
        .lookupFunction<
          Int32 Function(
            Pointer<Utf8>,
            Pointer<Utf8>,
            Pointer<Int32>,
            Pointer<Uint8>,
            Int32,
          ),
          int Function(
            Pointer<Utf8>,
            Pointer<Utf8>,
            Pointer<Int32>,
            Pointer<Uint8>,
            int,
          )
        >('torrentflow_add_magnet');

    _getTorrentInfo = _nativeLibrary
        .lookupFunction<
          Int32 Function(Int32, Pointer<Uint8>, Int32, Pointer<Uint8>, Int32),
          int Function(int, Pointer<Uint8>, int, Pointer<Uint8>, int)
        >('torrentflow_get_torrent_info');

    _pauseTorrent = _nativeLibrary
        .lookupFunction<
          Int32 Function(Int32, Pointer<Uint8>, Int32),
          int Function(int, Pointer<Uint8>, int)
        >('torrentflow_pause_torrent');

    _resumeTorrent = _nativeLibrary
        .lookupFunction<
          Int32 Function(Int32, Pointer<Uint8>, Int32),
          int Function(int, Pointer<Uint8>, int)
        >('torrentflow_resume_torrent');

    _removeTorrent = _nativeLibrary
        .lookupFunction<
          Int32 Function(Int32, Pointer<Uint8>, Int32),
          int Function(int, Pointer<Uint8>, int)
        >('torrentflow_remove_torrent');

    _removeTorrentAndDeleteFiles = _nativeLibrary
        .lookupFunction<
          Int32 Function(Int32, Pointer<Uint8>, Int32),
          int Function(int, Pointer<Uint8>, int)
        >('torrentflow_remove_torrent_and_delete_files');
  }

  int getLibtorrentVersion() {
    return _getVersion();
  }

  bool get isSessionRunning {
    return _isSessionRunning() == 1;
  }

  void startSession() {
    _executeWithErrorBuffer(_startSession);
  }

  void stopSession() {
    _executeWithErrorBuffer(_stopSession);
  }

  // Add a magnet link and return its internal TorrentFlow ID.
  int addMagnet(String magnetLink, String savePath) {
    const bufferSize = 512;

    final nativeMagnet = magnetLink.toNativeUtf8();
    final nativeSavePath = savePath.toNativeUtf8();
    final torrentId = calloc<Int32>();
    final errorBuffer = calloc<Uint8>(bufferSize);

    try {
      final result = _addMagnet(
        nativeMagnet,
        nativeSavePath,
        torrentId,
        errorBuffer,
        bufferSize,
      );

      _checkResult(result, errorBuffer, bufferSize);

      return torrentId.value;
    } finally {
      calloc.free(nativeMagnet);
      calloc.free(nativeSavePath);
      calloc.free(torrentId);
      calloc.free(errorBuffer);
    }
  }

  // Get the latest information about a torrent.
  Map<String, dynamic> getTorrentInfo(int torrentId) {
    const outputBufferSize = 4096;
    const errorBufferSize = 512;

    final outputBuffer = calloc<Uint8>(outputBufferSize);
    final errorBuffer = calloc<Uint8>(errorBufferSize);

    try {
      final result = _getTorrentInfo(
        torrentId,
        outputBuffer,
        outputBufferSize,
        errorBuffer,
        errorBufferSize,
      );

      _checkResult(result, errorBuffer, errorBufferSize);

      final bytes = outputBuffer.asTypedList(outputBufferSize);
      final endIndex = bytes.indexOf(0);

      final jsonString = utf8.decode(
        bytes.sublist(0, endIndex == -1 ? outputBufferSize : endIndex),
      );

      final decoded = jsonDecode(jsonString);

      return Map<String, dynamic>.from(decoded as Map);
    } finally {
      calloc.free(outputBuffer);
      calloc.free(errorBuffer);
    }
  }

  // Pause an individual torrent.
  void pauseTorrent(int torrentId) {
    _executeTorrentCommand(_pauseTorrent, torrentId);
  }

  // Resume an individual torrent.
  void resumeTorrent(int torrentId) {
    _executeTorrentCommand(_resumeTorrent, torrentId);
  }

  // Remove a torrent but preserve its downloaded files.
  void removeTorrent(int torrentId) {
    _executeTorrentCommand(_removeTorrent, torrentId);
  }

  // Remove a torrent and delete its downloaded files.
  void removeTorrentAndDeleteFiles(int torrentId) {
    _executeTorrentCommand(_removeTorrentAndDeleteFiles, torrentId);
  }

  void _executeTorrentCommand(
    int Function(int, Pointer<Uint8>, int) nativeFunction,
    int torrentId,
  ) {
    const bufferSize = 512;

    final errorBuffer = calloc<Uint8>(bufferSize);

    try {
      final result = nativeFunction(torrentId, errorBuffer, bufferSize);

      _checkResult(result, errorBuffer, bufferSize);
    } finally {
      calloc.free(errorBuffer);
    }
  }

  void _executeWithErrorBuffer(
    int Function(Pointer<Uint8>, int) nativeFunction,
  ) {
    const bufferSize = 512;

    final errorBuffer = calloc<Uint8>(bufferSize);

    try {
      final result = nativeFunction(errorBuffer, bufferSize);

      _checkResult(result, errorBuffer, bufferSize);
    } finally {
      calloc.free(errorBuffer);
    }
  }

  void _checkResult(int result, Pointer<Uint8> errorBuffer, int bufferSize) {
    if (result != 1) {
      final bytes = errorBuffer.asTypedList(bufferSize);
      final endIndex = bytes.indexOf(0);

      final message = utf8.decode(
        bytes.sublist(0, endIndex == -1 ? bufferSize : endIndex),
      );

      throw Exception(
        message.isEmpty ? 'Unknown native torrent error.' : message,
      );
    }
  }
}
