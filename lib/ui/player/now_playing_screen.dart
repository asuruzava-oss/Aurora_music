import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

import '../../core/format.dart';
import '../../providers/player_provider.dart';

class NowPlayingScreen extends ConsumerWidget {
  const NowPlayingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mediaItem = ref.watch(currentMediaItemProvider).value;
    final playback = ref.watch(playbackStateProvider).value;
    final position = ref.watch(positionProvider).value ?? Duration.zero;
    final duration = ref.watch(durationProvider).value;
    final shuffle = ref.watch(shuffleProvider).value ?? false;
    final repeat = ref.watch(repeatModeProvider).value ?? LoopMode.off;
    final handler = ref.watch(audioHandlerProvider);

    if (mediaItem == null) {
      return const Scaffold(body: Center(child: Text('Ничего не играет')));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Сейчас играет')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Spacer(),
            AspectRatio(
              aspectRatio: 1,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: mediaItem.artUri != null
                    ? CachedNetworkImage(
                        imageUrl: mediaItem.artUri.toString(),
                        fit: BoxFit.cover,
                        placeholder: (_, __) =>
                            const Center(child: CircularProgressIndicator()),
                        errorWidget: (_, __, ___) =>
                            const Center(child: Icon(Icons.music_note, size: 80)),
                      )
                    : const Center(child: Icon(Icons.music_note, size: 80)),
              ),
            ),
            const SizedBox(height: 24),
            Text(mediaItem.title,
                style: Theme.of(context).textTheme.titleLarge,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center),
            const SizedBox(height: 4),
            Text(mediaItem.artist ?? '',
                style: TextStyle(color: Colors.white.withOpacity(0.6)),
                textAlign: TextAlign.center),
            const Spacer(),
            Slider(
              value: duration != null
                  ? position.inMilliseconds
                      .clamp(0, duration.inMilliseconds)
                      .toDouble()
                  : 0,
              max: duration?.inMilliseconds.toDouble() ?? 1,
              onChanged: (v) =>
                  handler.seek(Duration(milliseconds: v.toInt())),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(formatDuration(position)),
                Text(formatDuration(duration)),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                IconButton(
                  icon: Icon(Icons.shuffle,
                      color: shuffle ? Theme.of(context).colorScheme.primary : null),
                  onPressed: handler.toggleShuffle,
                ),
                IconButton(
                  icon: const Icon(Icons.skip_previous, size: 36),
                  onPressed: handler.skipToPrevious,
                ),
                CircleAvatar(
                  radius: 32,
                  child: IconButton(
                    icon: Icon(
                      playback?.playing == true ? Icons.pause : Icons.play_arrow,
                      size: 36,
                    ),
                    onPressed: () {
                      if (playback?.playing == true) {
                        handler.pause();
                      } else {
                        handler.play();
                      }
                    },
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.skip_next, size: 36),
                  onPressed: handler.skipToNext,
                ),
                IconButton(
                  icon: Icon(
                    Icons.repeat,
                    color: repeat != LoopMode.off
                        ? Theme.of(context).colorScheme.primary
                        : null,
                  ),
                  onPressed: handler.cycleRepeatMode,
                ),
              ],
            ),
            const Spacer(),
            const _QueueView(),
          ],
        ),
      ),
    );
  }
}

class _QueueView extends ConsumerWidget {
  const _QueueView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final queue = ref.watch(queueProvider).value ?? [];
    final current = ref.watch(currentMediaItemProvider).value;
    if (queue.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: 140,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Очередь', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 4),
          Expanded(
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: queue.length,
              itemBuilder: (context, index) {
                final item = queue[index];
                final active = current?.id == item.id;
                return Container(
                  width: 110,
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: active
                        ? Theme.of(context).colorScheme.primary.withOpacity(0.25)
                        : Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: item.artUri != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: CachedNetworkImage(
                                  imageUrl: item.artUri.toString(),
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                ),
                              )
                            : const Icon(Icons.music_note),
                      ),
                      const SizedBox(height: 4),
                      Text(item.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12)),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
