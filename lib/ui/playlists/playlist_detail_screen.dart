import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/playlist.dart';
import '../../providers/player_provider.dart';
import '../../providers/playlist_provider.dart';
import '../widgets/track_tile.dart';

class PlaylistDetailScreen extends ConsumerWidget {
  final Playlist playlist;

  const PlaylistDetailScreen({super.key, required this.playlist});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(playlistsProvider).firstWhere(
          (p) => p.id == playlist.id,
          orElse: () => playlist,
        );

    return Scaffold(
      appBar: AppBar(title: Text(current.name)),
      body: current.tracks.isEmpty
          ? const Center(child: Text('Плейлист пуст — добавьте треки из поиска'))
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: FilledButton.icon(
                    icon: const Icon(Icons.play_arrow),
                    label: const Text('Воспроизвести всё'),
                    onPressed: () => ref
                        .read(audioHandlerProvider)
                        .playQueue(current.tracks),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: current.tracks.length,
                    itemBuilder: (context, index) => Dismissible(
                      key: ValueKey(current.tracks[index].id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        color: Colors.redAccent,
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        child: const Icon(Icons.delete, color: Colors.white),
                      ),
                      onDismissed: (_) => ref
                          .read(playlistsProvider.notifier)
                          .removeTrack(current.id, current.tracks[index].id),
                      child: TrackTile(
                        track: current.tracks[index],
                        contextTracks: current.tracks,
                        contextIndex: index,
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
