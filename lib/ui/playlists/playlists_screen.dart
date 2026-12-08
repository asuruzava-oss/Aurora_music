import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/playlist_provider.dart';
import 'playlist_detail_screen.dart';

class PlaylistsScreen extends ConsumerWidget {
  const PlaylistsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playlists = ref.watch(playlistsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Плейлисты'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _createPlaylist(context, ref),
          ),
        ],
      ),
      body: playlists.isEmpty
          ? const Center(
              child: Text('Создайте первый плейлист кнопкой «+» выше'),
            )
          : ListView.builder(
              itemCount: playlists.length,
              itemBuilder: (context, index) {
                final p = playlists[index];
                return ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.queue_music)),
                  title: Text(p.name),
                  subtitle: Text('${p.tracks.length} треков'),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () =>
                        ref.read(playlistsProvider.notifier).delete(p.id),
                  ),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => PlaylistDetailScreen(playlist: p),
                    ),
                  ),
                );
              },
            ),
    );
  }

  void _createPlaylist(BuildContext context, WidgetRef ref) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Новый плейлист'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Название'),
          onSubmitted: (v) => _submit(context, ref, controller.text),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => _submit(context, ref, controller.text),
            child: const Text('Создать'),
          ),
        ],
      ),
    );
  }

  void _submit(BuildContext context, WidgetRef ref, String name) {
    if (name.trim().isEmpty) return;
    ref.read(playlistsProvider.notifier).create(name);
    Navigator.pop(context);
  }
}
