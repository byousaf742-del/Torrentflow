import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database_provider.dart';
import '../../core/torrent_engine/torrent_completion.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/torrent_list_item.dart';

class CompletedScreen extends ConsumerWidget {
  const CompletedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final torrentsAsync = ref.watch(torrentsProvider);

    return torrentsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'Unable to load completed torrents.\n$error',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.redAccent),
          ),
        ),
      ),
      data: (torrents) {
        final completedTorrents = torrents.where(isTorrentCompleted).toList();

        if (completedTorrents.isEmpty) {
          return const EmptyState(
            icon: Icons.check_circle_outline_rounded,
            title: 'Nothing completed yet',
            subtitle:
                'Torrents will move here when their downloads are finished.',
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          itemCount: completedTorrents.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            return TorrentListItem(torrent: completedTorrents[index]);
          },
        );
      },
    );
  }
}
