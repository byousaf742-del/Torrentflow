import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

// Stores information about torrents added to TorrentFlow.
class Torrents extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get infoHash => text().unique()();

  TextColumn get name => text()();

  TextColumn get magnetLink => text().nullable()();

  TextColumn get torrentFilePath => text().nullable()();

  TextColumn get downloadPath => text()();

  IntColumn get totalSize => integer().withDefault(const Constant(0))();

  RealColumn get progress => real().withDefault(const Constant(0.0))();

  IntColumn get downloadRate => integer().withDefault(const Constant(0))();

  IntColumn get uploadRate => integer().withDefault(const Constant(0))();

  TextColumn get status => text().withDefault(const Constant('queued'))();

  BoolColumn get isPublished => boolean().withDefault(const Constant(false))();

  TextColumn get publishedPath => text().nullable()();

  DateTimeColumn get addedAt => dateTime().withDefault(currentDateAndTime)();

  DateTimeColumn get completedAt => dateTime().nullable()();
}

// Stores application preferences as key-value pairs.
class AppSettings extends Table {
  TextColumn get key => text()();

  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

@DriftDatabase(tables: [Torrents, AppSettings])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(driftDatabase(name: 'torrentflow'));

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.addColumn(torrents, torrents.downloadRate);
        await m.addColumn(torrents, torrents.uploadRate);
      }

      if (from < 3) {
        await m.addColumn(torrents, torrents.isPublished);
        await m.addColumn(torrents, torrents.publishedPath);
      }
    },
  );

  // Retrieve all saved torrents, newest first.
  Future<List<Torrent>> getAllTorrents() {
    return (select(torrents)..orderBy([
          (t) => OrderingTerm(expression: t.addedAt, mode: OrderingMode.desc),
        ]))
        .get();
  }

  // Watch the database for changes.
  Stream<List<Torrent>> watchAllTorrents() {
    return (select(torrents)..orderBy([
          (t) => OrderingTerm(expression: t.addedAt, mode: OrderingMode.desc),
        ]))
        .watch();
  }

  // Insert or replace a torrent record using its info hash.
  Future<int> saveTorrent(TorrentsCompanion torrent) {
    return into(torrents).insert(
      torrent,
      onConflict: DoUpdate((_) => torrent, target: [torrents.infoHash]),
    );
  }

  // Delete a torrent record by its info hash.
  Future<int> deleteTorrent(String infoHash) {
    return (delete(torrents)..where((t) => t.infoHash.equals(infoHash))).go();
  }

  // Save an application preference.
  Future<void> saveSetting(String key, String value) async {
    await into(appSettings).insertOnConflictUpdate(
      AppSettingsCompanion.insert(key: key, value: value),
    );
  }

  // Read an application preference.
  Future<String?> getSetting(String key) async {
    final result = await (select(
      appSettings,
    )..where((s) => s.key.equals(key))).getSingleOrNull();

    return result?.value;
  }
}
