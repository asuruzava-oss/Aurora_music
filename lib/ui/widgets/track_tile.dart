import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format.dart';
import '../../models/track.dart';
import '../../providers/downloads_provider.dart';
import '../../providers/favorites_provider.dart';
import '../../providers/player_provider.dart';
import '../../providers/playlist_provider.dart';
import '../../providers/source_provider.dart';

class TrackTile extends ConsumerWidget {
  final Track track;
  final VoidCallback? onTap;
  final List<Track>? contextTracks;
  final int? contextIndex;

  const TrackTile({
    super.key,
    required this.track,
    this.onTap,
    this.contextTracks,
    this.contextIndex,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isFavorite = ref.watch(
      favoritesProvider.select((f) => f.any((t) => t.id == track.id)),
    );

    return ListTile(
      leading: _Artwork(url: track.artworkUrl),
      title: Text(track.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        track.artist,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(color: Colors.white.withOpacity(0.6)),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (track.duration != null)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Text(
                formatDuration(track.duration),
                style: TextStyle(
                  color: Colors.white.withOpacity(0.5),
                  fontSize: 12,
                ),
              ),
            ),
          IconButton(
            icon: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,
              color: isFavorite ? Colors.redAccent : Colors.white70,
              size: 20,
            ),
            onPressed: () => ref.read(favoritesProvider.notifier).toggle(track),
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: Colors.white70),
            onSelected: (value) => _onMenu(context, ref, value),
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'play', child: Text('Воспроизвести')),
              const PopupMenuItem(value: 'queue', child: Text('Добавить в очередь')),
              const PopupMenuItem(value: 'playlist', child: Text('Добавить в плейлист')),
              PopupMenuItem(
                value: 'download',
                enabled: track.playable,
                child: const Text('Скачать на устройство'),
              ),
            ],
          ),
        ],
      ),
      onTap: onTap ?? () => _play(context, ref),
    );
  }

  Future<void> _play(BuildContext context, WidgetRef ref) async {
    final handler = ref.read(audioHandlerProvider);
    var effective = track;
    if (!effective.playable) {
      final url = await ref
          .read(sourceRegistryProvider)
          .byId(track.sourceId)
          .resolveStreamUrl(track);
      if (url == null) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Этот источник не отдаёт прямой поток для воспроизведения'),
            ),
          );
        }
        return;
      }
      effective = track.copyWith(streamUrl: url);
    }
    if (contextTracks != null && contextIndex != null) {
      final resolved = <Track>[
        for (var i = 0; i < contextTracks!.length; i++)
          i == contextIndex ? effective : contextTracks![i],
      ];
      await handler.playQueue(resolved, startIndex: contextIndex!);
    } else {
      await handler.playTrack(effective);
    }
  }

  void _onMenu(BuildContext context, WidgetRef ref, String value) {
    switch (value) {
      case 'play':
        _play(context, ref);
        break;
      case 'queue':
        ref.read(audioHandlerProvider).addToQueue(track);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Добавлено в очередь')),
        );
        break;
      case 'playlist':
        _showPlaylistPicker(context, ref);
        break;
      case 'download':
        _download(context, ref);
        break;
    }
  }

  Future<void> _download(BuildContext context, WidgetRef ref) async {
    if (!track.playable) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Этот источник не отдаёт прямой поток — скачать нельзя'),
        ),
      );
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Скачивание…')),
    );
    final saved = await ref.read(downloadServiceProvider).download(track);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(saved != null
            ? 'Сохранено: ${saved.title}'
            : 'Не удалось скачать трек'),
      ),
    );
  }

  void _showPlaylistPicker(BuildContext context, WidgetRef ref) {
    final playlists = ref.read(playlistsProvider);
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('Добавить в плейлист',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
            if (playlists.isEmpty)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text('Сначала создайте плейлист во вкладке «Плейлисты»'),
              )
            else
              ...playlists.map(
                (p) => ListTile(
                  leading: const Icon(Icons.queue_music),
                  title: Text(p.name),
                  onTap: () {
                    ref.read(playlistsProvider.notifier).addTrack(p.id, track);
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Добавлено в «${p.name}»')),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Artwork extends StatelessWidget {
  final String? url;
  const _Artwork({this.url});

  @override
  Widget build(BuildContext context) {
    if (url == null || url!.isEmpty) {
      return const CircleAvatar(
        child: Icon(Icons.music_note, color: Colors.white70),
      );
    }
    return CircleAvatar(
      backgroundImage: CachedNetworkImageProvider(url!),
      onBackgroundImageError: (_, __) {},
      child: url!.isEmpty ? const Icon(Icons.music_note) : null,
    );
  }
}
