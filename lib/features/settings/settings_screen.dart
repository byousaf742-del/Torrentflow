import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database_provider.dart';
import '../../core/storage/download_storage_service.dart';
import '../../core/torrent_engine/torrent_engine_provider.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  DownloadStorageService? _storageService;

  String? _customFolderUri;
  bool _isLoadingFolder = true;
  bool _isPickingFolder = false;

  @override
  void initState() {
    super.initState();
    _loadDownloadFolder();
  }

  Future<void> _loadDownloadFolder() async {
    try {
      final database = ref.read(databaseProvider);

      _storageService = DownloadStorageService(database: database);

      final folderUri = await _storageService!.getCustomFolder();

      if (!mounted) return;

      setState(() {
        _customFolderUri = folderUri;
        _isLoadingFolder = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isLoadingFolder = false;
      });

      _showMessage('Could not load download location: $error');
    }
  }

  Future<void> _selectDownloadFolder() async {
    if (_storageService == null || _isPickingFolder) return;

    setState(() {
      _isPickingFolder = true;
    });

    try {
      final folderUri = await _storageService!.pickCustomFolder();

      // The user may have cancelled the folder picker.
      if (folderUri == null || folderUri.isEmpty) return;

      await _storageService!.saveCustomFolder(folderUri);

      if (!mounted) return;

      setState(() {
        _customFolderUri = folderUri;
      });

      _showMessage('Custom download folder saved.');
    } catch (error) {
      if (mounted) {
        _showMessage('Could not select folder: $error');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isPickingFolder = false;
        });
      }
    }
  }

  Future<void> _useDefaultFolder() async {
    if (_storageService == null) return;

    try {
      await _storageService!.useDefaultFolder();

      if (!mounted) return;

      setState(() {
        _customFolderUri = null;
      });

      _showMessage('Default download folder restored.');
    } catch (error) {
      if (mounted) {
        _showMessage('Could not restore default folder: $error');
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final engineState = ref.watch(torrentEngineProvider);
    final savedTorrents = ref.watch(torrentsProvider);

    final hasSavedTorrents = savedTorrents.maybeWhen(
      data: (torrents) => torrents.isNotEmpty,
      orElse: () => true,
    );
    final engineController = ref.read(torrentEngineProvider.notifier);

    final engineWorker = ref.read(torrentEngineWorkerProvider);

    final isBusy = engineState.isLoading;
    final sessionRunning = engineState.asData?.value ?? false;
    final engineError = engineState.hasError
        ? engineState.error.toString()
        : null;

    final downloadLocationSubtitle = _isLoadingFolder
        ? 'Loading download location...'
        : _customFolderUri == null
        ? 'Internal Storage/Download/TorrentFlow'
        : 'Custom folder selected';

    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 12),
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Text(
            'DOWNLOAD SETTINGS',
            style: TextStyle(
              color: Colors.white54,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 1,
            ),
          ),
        ),
        ListTile(
          leading: const Icon(Icons.folder_outlined, color: Colors.white70),
          title: const Text('Download location'),
          subtitle: Text(
            downloadLocationSubtitle,
            style: const TextStyle(color: Colors.white54),
          ),
          trailing: _isPickingFolder
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : _customFolderUri != null
              ? IconButton(
                  tooltip: 'Use default folder',
                  onPressed: _useDefaultFolder,
                  icon: const Icon(Icons.restore),
                )
              : const Icon(Icons.chevron_right, color: Colors.white38),
          onTap: _isLoadingFolder || _isPickingFolder
              ? null
              : _selectDownloadFolder,
        ),
        _buildSettingTile(
          icon: Icons.speed_rounded,
          title: 'Speed limits',
          subtitle: 'Configure download and upload limits',
        ),
        _buildSettingTile(
          icon: Icons.wifi_rounded,
          title: 'Network preferences',
          subtitle: 'Wi-Fi and mobile data preferences',
        ),
        const Divider(height: 32),
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Text(
            'NATIVE ENGINE TEST',
            style: TextStyle(
              color: Colors.white54,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 1,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        sessionRunning
                            ? Icons.check_circle
                            : Icons.circle_outlined,
                        color: sessionRunning
                            ? Colors.greenAccent
                            : Colors.white54,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          isBusy
                              ? 'Initializing / Processing'
                              : sessionRunning
                              ? 'Session Running'
                              : 'Session Stopped',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    engineError ??
                        (isBusy
                            ? 'Connecting to native engine...'
                            : sessionRunning
                            ? 'Native libtorrent session is running.'
                            : 'Engine is initialized. Session is stopped.'),
                    style: const TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                  if (engineWorker.libtorrentVersion != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Libtorrent version: '
                      '${engineWorker.libtorrentVersion}',
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 12,
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: isBusy || sessionRunning
                          ? null
                          : engineController.startSession,
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: const Text('Start Engine Session'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: isBusy || !sessionRunning || hasSavedTorrents
                          ? null
                          : engineController.stopSession,
                      icon: const Icon(Icons.stop_rounded),
                      label: const Text('Stop Engine Session'),
                    ),
                  ),
                  if (isBusy) ...[
                    const SizedBox(height: 16),
                    const LinearProgressIndicator(),
                  ],
                ],
              ),
            ),
          ),
        ),
        const Divider(height: 32),
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Text(
            'ABOUT',
            style: TextStyle(
              color: Colors.white54,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 1,
            ),
          ),
        ),
        const ListTile(
          leading: Icon(Icons.info_outline_rounded, color: Colors.white70),
          title: Text('TorrentFlow'),
          subtitle: Text(
            'Version 1.0.0 · Powered by libtorrent 2.1.2',
            style: TextStyle(color: Colors.white54),
          ),
        ),
      ],
    );
  }

  Widget _buildSettingTile({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return ListTile(
      leading: Icon(icon, color: Colors.white70),
      title: Text(title),
      subtitle: Text(subtitle, style: const TextStyle(color: Colors.white54)),
      trailing: const Icon(Icons.chevron_right, color: Colors.white38),
      onTap: () {
        // Settings functionality will be implemented later.
      },
    );
  }
}
