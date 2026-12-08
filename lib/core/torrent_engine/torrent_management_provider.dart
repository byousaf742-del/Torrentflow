import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../database/database_provider.dart';
import 'torrent_engine_provider.dart';
import 'torrent_management_service.dart';

final torrentManagementServiceProvider = Provider<TorrentManagementService>((
  ref,
) {
  final database = ref.watch(databaseProvider);
  final worker = ref.watch(torrentEngineWorkerProvider);

  final service = TorrentManagementService(database: database, worker: worker);

  ref.onDispose(service.dispose);

  return service;
});

final torrentManagementInitializationProvider = FutureProvider<void>((
  ref,
) async {
  final service = ref.watch(torrentManagementServiceProvider);

  await service.initialize();
});
