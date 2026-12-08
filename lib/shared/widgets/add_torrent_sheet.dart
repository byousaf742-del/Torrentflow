import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/torrent_engine/torrent_management_provider.dart';

class AddTorrentSheet extends ConsumerStatefulWidget {
  const AddTorrentSheet({super.key});

  @override
  ConsumerState<AddTorrentSheet> createState() => _AddTorrentSheetState();
}

class _AddTorrentSheetState extends ConsumerState<AddTorrentSheet> {
  final TextEditingController _magnetController = TextEditingController();

  String? _validationMessage;
  bool _isValid = false;
  bool _isAdding = false;

  @override
  void dispose() {
    _magnetController.dispose();
    super.dispose();
  }

  void _validateInput(String value) {
    final input = value.trim();
    final valid = input.startsWith('magnet:?');

    setState(() {
      _isValid = valid;
      _validationMessage = input.isEmpty
          ? null
          : valid
          ? 'Magnet link format detected.'
          : 'Invalid input. A magnet link must start with magnet:?.';
    });
  }

  Future<void> _submitMagnetLink() async {
    final input = _magnetController.text.trim();

    if (!input.startsWith('magnet:?')) {
      _validateInput(input);
      return;
    }

    setState(() {
      _isAdding = true;
      _validationMessage = null;
    });

    try {
      final directory = await getApplicationDocumentsDirectory();

      final service = ref.read(torrentManagementServiceProvider);

      await service.addMagnet(magnetLink: input, downloadPath: directory.path);

      if (!mounted) return;

      Navigator.of(context).pop();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Torrent added successfully.')),
      );
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isAdding = false;
        _isValid = false;
        _validationMessage = 'Unable to add torrent: $error';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Add Torrent',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            const Text(
              'Add a torrent using its magnet link.',
              style: TextStyle(color: Colors.white54),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _magnetController,
              onChanged: _validateInput,
              enabled: !_isAdding,
              minLines: 3,
              maxLines: 5,
              keyboardType: TextInputType.url,
              decoration: InputDecoration(
                hintText: 'Paste magnet link here...',
                filled: true,
                fillColor: const Color(0xFF2C2C2E),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                prefixIcon: const Padding(
                  padding: EdgeInsets.only(bottom: 42),
                  child: Icon(Icons.link_rounded),
                ),
              ),
            ),
            if (_validationMessage != null) ...[
              const SizedBox(height: 10),
              Text(
                _validationMessage!,
                style: TextStyle(
                  color: _isValid ? Colors.greenAccent : Colors.redAccent,
                  fontSize: 13,
                ),
              ),
            ],
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _isAdding
                  ? null
                  : () {
                      setState(() {
                        _validationMessage =
                            'Torrent file import will be implemented later.';
                        _isValid = false;
                      });
                    },
              icon: const Icon(Icons.folder_open_rounded),
              label: const Text('Choose .torrent file'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
                foregroundColor: Colors.white70,
                side: const BorderSide(color: Colors.white24),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton(
                onPressed:
                    _magnetController.text.trim().isNotEmpty && !_isAdding
                    ? _submitMagnetLink
                    : null,
                child: _isAdding
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Add Torrent'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
