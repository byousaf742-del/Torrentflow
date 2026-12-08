import 'package:flutter/services.dart';

import '../database/app_database.dart';

class DownloadStorageService {
  DownloadStorageService({required AppDatabase database})
    : _database = database;

  final AppDatabase _database;

  static const MethodChannel _channel = MethodChannel('torrentflow/storage');

  static const String _customFolderKey = 'custom_download_folder_uri';

  Future<String?> pickCustomFolder() {
    return _channel.invokeMethod<String>('pickCustomFolder');
  }

  Future<void> saveCustomFolder(String folderUri) {
    return _database.saveSetting(_customFolderKey, folderUri);
  }

  Future<String?> getCustomFolder() async {
    final uri = await _database.getSetting(_customFolderKey);

    if (uri == null || uri.isEmpty) return null;

    return uri;
  }

  Future<void> useDefaultFolder() {
    return _database.saveSetting(_customFolderKey, '');
  }

  /// Publishes a completed file or directory to Android storage.
  ///
  /// Returns the number of files copied.
  Future<int> publishCompletedTorrent({required String sourcePath}) async {
    final destinationUri = await getCustomFolder();

    final copiedFiles = await _channel.invokeMethod<int>(
      'publishCompletedTorrent',
      {'sourcePath': sourcePath, 'destinationUri': destinationUri},
    );

    if (copiedFiles == null) {
      throw StateError('Android did not return a publishing result.');
    }

    return copiedFiles;
  }
}
