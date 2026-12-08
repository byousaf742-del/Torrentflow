import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database_provider.dart';
import '../../core/torrent_engine/torrent_completion.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/torrent_list_item.dart';

class DownloadsScreen extends ConsumerWidget {
  const DownloadsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final torrentsAsync = ref.watch(torrentsProvider);

    return torrentsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'Unable to load downloads.\n$error',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.redAccent),
          ),
        ),
      ),
      data: (torrents) {
        final activeTorrents = torrents
            .where((torrent) => !isTorrentCompleted(torrent))
            .toList();

        if (activeTorrents.isEmpty) {
          return const EmptyState(
            icon: Icons.download_for_offline_outlined,
            title: 'No downloads yet',
            subtitle:
                'Your active torrents will appear here. Tap Add Torrent to get started.',
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
          itemCount: activeTorrents.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            return TorrentListItem(torrent: activeTorrents[index]);
          },
        );
      },
    );
  }
}
