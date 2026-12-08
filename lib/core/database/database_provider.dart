import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_database.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();

  ref.onDispose(() {
    database.close();
  });

  return database;
});

final torrentsProvider = StreamProvider<List<Torrent>>((ref) {
  final database = ref.watch(databaseProvider);

  return database.watchAllTorrents();
});
