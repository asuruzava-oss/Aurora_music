import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/player_provider.dart';
import 'now_playing_screen.dart';

class MiniPlayer extends ConsumerWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mediaItem = ref.watch(currentMediaItemProvider).value;
    final playback = ref.watch(playbackStateProvider).value;
    final position = ref.watch(positionProvider).value ?? Duration.zero;
    final duration = ref.watch(durationProvider).value;
    if (mediaItem == null) return const SizedBox.shrink();

    final progress = duration != null && duration.inMilliseconds > 0
        ? position.inMilliseconds / duration.inMilliseconds
        : 0.0;

    return GestureDetector(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const NowPlayingScreen()),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            LinearProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              minHeight: 2,
            ),
            ListTile(
              leading: mediaItem.artUri != null
                  ? CircleAvatar(
                      backgroundImage: CachedNetworkImageProvider(
                        mediaItem.artUri.toString(),
                      ),
                    )
                  : const CircleAvatar(child: Icon(Icons.music_note)),
              title: Text(mediaItem.title,
                  maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: Text(mediaItem.artist ?? '',
                  maxLines: 1, overflow: TextOverflow.ellipsis),
              trailing: IconButton(
                icon: Icon(
                  playback?.playing == true ? Icons.pause : Icons.play_arrow,
                ),
                onPressed: () {
                  if (playback?.playing == true) {
                    ref.read(audioHandlerProvider).pause();
                  } else {
                    ref.read(audioHandlerProvider).play();
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
