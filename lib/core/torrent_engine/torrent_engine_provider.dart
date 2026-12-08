import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'torrent_engine_worker.dart';

final torrentEngineWorkerProvider = Provider<TorrentEngineWorker>((ref) {
  final worker = TorrentEngineWorker();

  ref.onDispose(() {
    worker.dispose();
  });

  return worker;
});

final torrentEngineProvider =
    AsyncNotifierProvider<TorrentEngineController, bool>(
      TorrentEngineController.new,
    );

class TorrentEngineController extends AsyncNotifier<bool> {
  late final TorrentEngineWorker _worker;

  @override
  Future<bool> build() async {
    _worker = ref.watch(torrentEngineWorkerProvider);

    await _worker.initialize();

    return _worker.getSessionStatus();
  }

  Future<void> startSession() async {
    state = const AsyncLoading();

    state = await AsyncValue.guard(() async {
      await _worker.startSession();
      return _worker.getSessionStatus();
    });
  }

  Future<void> stopSession() async {
    state = const AsyncLoading();

    state = await AsyncValue.guard(() async {
      await _worker.stopSession();
      return _worker.getSessionStatus();
    });
  }

  int? get libtorrentVersion => _worker.libtorrentVersion;
}
