import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/app_database.dart';
import '../../core/torrent_engine/torrent_management_provider.dart';
import '../../core/torrent_engine/torrent_completion.dart';

class TorrentListItem extends ConsumerStatefulWidget {
  final Torrent torrent;

  const TorrentListItem({super.key, required this.torrent});

  @override
  ConsumerState<TorrentListItem> createState() => _TorrentListItemState();
}

class _TorrentListItemState extends ConsumerState<TorrentListItem> {
  bool _isProcessing = false;

  Color _statusColor() {
    switch (widget.torrent.status.toLowerCase()) {
      case 'downloading':
        return const Color(0xFF2979FF);
      case 'completed':
      case 'finished':
      case 'seeding':
        return Colors.green;
      case 'paused':
        return Colors.orange;
      case 'error':
      case 'restore_failed':
        return Colors.redAccent;
      default:
        return Colors.white54;
    }
  }

  String _statusLabel() {
    switch (widget.torrent.status.toLowerCase()) {
      case 'downloading':
        return 'Downloading';
      case 'completed':
      case 'finished':
        return 'Completed';
      case 'paused':
        return 'Paused';
      case 'error':
        return 'Error';
      case 'downloading_metadata':
        return 'Getting metadata';
      case 'queued':
        return 'Queued';
      case 'seeding':
        return 'Seeding';
      case 'restore_failed':
        return 'Restore failed';
      default:
        return widget.torrent.status;
    }
  }

  String _formatBytes(int bytes) {
    if (bytes <= 0) return '0 B';

    const units = ['B', 'KB', 'MB', 'GB', 'TB'];
    double size = bytes.toDouble();
    int unitIndex = 0;

    while (size >= 1024 && unitIndex < units.length - 1) {
      size /= 1024;
      unitIndex++;
    }

    return '${size.toStringAsFixed(1)} ${units[unitIndex]}';
  }

  Future<void> _runAction(
    Future<void> Function() action,
    String successMessage,
  ) async {
    if (_isProcessing) return;

    setState(() => _isProcessing = true);

    try {
      await action();

      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(successMessage)));
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Operation failed: $error'),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  Future<void> _pauseTorrent() async {
    final service = ref.read(torrentManagementServiceProvider);

    await _runAction(
      () => service.pauseTorrent(widget.torrent.id),
      'Torrent paused.',
    );
  }

  Future<void> _resumeTorrent() async {
    final service = ref.read(torrentManagementServiceProvider);

    await _runAction(
      () => service.resumeTorrent(widget.torrent.id),
      'Torrent resumed.',
    );
  }

  Future<void> _refreshTorrent() async {
    final service = ref.read(torrentManagementServiceProvider);

    await _runAction(() async {
      await service.refreshTorrent(widget.torrent.id);
    }, 'Torrent information refreshed.');
  }

  Future<void> _removeTorrent({required bool deleteFiles}) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          deleteFiles ? 'Delete torrent and files?' : 'Remove torrent?',
        ),
        content: Text(
          deleteFiles
              ? 'This will remove the torrent and request deletion of its downloaded files. This action cannot be undone.'
              : 'This will remove the torrent from TorrentFlow but keep its downloaded files.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(deleteFiles ? 'Delete' : 'Remove'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final service = ref.read(torrentManagementServiceProvider);

    await _runAction(
      () async {
        if (deleteFiles) {
          await service.removeTorrentAndDeleteFiles(widget.torrent.id);
        } else {
          await service.removeTorrent(widget.torrent.id);
        }
      },
      deleteFiles
          ? 'Torrent removed. File deletion was requested.'
          : 'Torrent removed. Downloaded files were kept.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final torrent = widget.torrent;
    final progress = torrent.progress.clamp(0.0, 1.0).toDouble();
    final percentage = (progress * 100).toStringAsFixed(1);
    final isPaused = torrent.status.toLowerCase() == 'paused';
    final isCompleted = isTorrentCompleted(torrent);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.insert_drive_file_outlined,
                  color: Colors.white70,
                  size: 22,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    torrent.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (_isProcessing)
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                else
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert, color: Colors.white54),
                    onSelected: (value) {
                      switch (value) {
                        case 'pause':
                          _pauseTorrent();
                          break;
                        case 'resume':
                          _resumeTorrent();
                          break;
                        case 'refresh':
                          _refreshTorrent();
                          break;
                        case 'remove':
                          _removeTorrent(deleteFiles: false);
                          break;
                        case 'delete':
                          _removeTorrent(deleteFiles: true);
                          break;
                      }
                    },
                    itemBuilder: (context) => [
                      if (!isPaused && !isCompleted)
                        const PopupMenuItem(
                          value: 'pause',
                          child: ListTile(
                            leading: Icon(Icons.pause),
                            title: Text('Pause'),
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                      if (isPaused)
                        const PopupMenuItem(
                          value: 'resume',
                          child: ListTile(
                            leading: Icon(Icons.play_arrow),
                            title: Text('Resume'),
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                      const PopupMenuItem(
                        value: 'refresh',
                        child: ListTile(
                          leading: Icon(Icons.refresh),
                          title: Text('Refresh'),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                      const PopupMenuDivider(),
                      const PopupMenuItem(
                        value: 'remove',
                        child: ListTile(
                          leading: Icon(Icons.remove_circle_outline),
                          title: Text('Remove'),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: ListTile(
                          leading: Icon(
                            Icons.delete_outline,
                            color: Colors.redAccent,
                          ),
                          title: Text(
                            'Remove and delete files',
                            style: TextStyle(color: Colors.redAccent),
                          ),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _statusLabel(),
                  style: TextStyle(
                    color: _statusColor(),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '$percentage%',
                  style: const TextStyle(fontSize: 12, color: Colors.white70),
                ),
              ],
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              borderRadius: BorderRadius.circular(10),
              backgroundColor: Colors.white12,
              valueColor: AlwaysStoppedAnimation<Color>(_statusColor()),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Text(
                  _formatBytes(torrent.totalSize),
                  style: const TextStyle(fontSize: 12, color: Colors.white54),
                ),
                const Spacer(),
                const Icon(
                  Icons.arrow_downward,
                  size: 13,
                  color: Colors.white54,
                ),
                const SizedBox(width: 4),
                Text(
                  '${(torrent.downloadRate / 1024).toStringAsFixed(1)} KB/s',
                  style: const TextStyle(fontSize: 12, color: Colors.white54),
                ),
                const SizedBox(width: 12),
                const Icon(Icons.arrow_upward, size: 13, color: Colors.white54),
                const SizedBox(width: 4),
                Text(
                  '${(torrent.uploadRate / 1024).toStringAsFixed(1)} KB/s',
                  style: const TextStyle(fontSize: 12, color: Colors.white54),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
