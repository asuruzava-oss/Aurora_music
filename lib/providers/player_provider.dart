import 'package:audio_service/audio_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

import '../services/audio_handler.dart';

final audioHandlerProvider = Provider<AuroraAudioHandler>(
  (ref) => AuroraAudioHandler.instance,
);

final queueProvider = StreamProvider<List<MediaItem>>(
  (ref) => ref.watch(audioHandlerProvider).queue.stream,
);

final currentMediaItemProvider = StreamProvider<MediaItem?>(
  (ref) => ref.watch(audioHandlerProvider).mediaItem.stream,
);

final playbackStateProvider = StreamProvider<PlaybackState>(
  (ref) => ref.watch(audioHandlerProvider).playbackState.stream,
);

final positionProvider = StreamProvider<Duration>(
  (ref) => ref.watch(audioHandlerProvider).player.positionStream,
);

final durationProvider = StreamProvider<Duration?>(
  (ref) => ref.watch(audioHandlerProvider).player.durationStream,
);

final shuffleProvider = StreamProvider<bool>(
  (ref) => ref.watch(audioHandlerProvider).shuffleState.stream,
);

final repeatModeProvider = StreamProvider<LoopMode>(
  (ref) => ref.watch(audioHandlerProvider).repeatMode.stream,
);
