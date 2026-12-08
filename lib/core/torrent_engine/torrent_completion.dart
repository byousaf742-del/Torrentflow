import '../database/app_database.dart';

bool isTorrentCompleted(Torrent torrent) {
  final status = torrent.status.toLowerCase();

  return torrent.progress >= 1.0 ||
      status == 'completed' ||
      status == 'finished' ||
      status == 'seeding';
}
