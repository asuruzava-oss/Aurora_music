import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:just_audio/just_audio.dart';
import 'package:rxdart/rxdart.dart';

import '../models/track.dart';

/// Фоновый обработчик воспроизведения: just_audio + медиасессия audio_service.
class AuroraAudioHandler extends BaseAudioHandler with SeekHandler {
  static AuroraAudioHandler? _instance;

  final AudioPlayer player = AudioPlayer();
  ConcatenatingAudioSource? _source;
  final List<Track> _tracks = [];

  final BehaviorSubject<bool> shuffleState = BehaviorSubject.seeded(false);
  final BehaviorSubject<LoopMode> repeatMode =
      BehaviorSubject.seeded(LoopMode.off);

  AuroraAudioHandler._() {
    _playerSubscription = player.playbackEventStream.listen(_onPlaybackEvent);
    player.currentIndexStream.listen((index) {
      if (index != null && index < _mediaItems.length) {
        mediaItem.add(_mediaItems[index]);
      }
    });
  }

  factory AuroraAudioHandler() {
    _instance ??= AuroraAudioHandler._();
    return _instance!;
  }

  static AuroraAudioHandler get instance {
    assert(_instance != null, 'Call AuroraAudioHandler() first');
    return _instance!;
  }

  late final StreamSubscription<PlaybackEvent> _playerSubscription;
  List<MediaItem> _mediaItems = [];

  // --- Queue management ----------------------------------------------------

  List<Track> get tracks => List.unmodifiable(_tracks);

  Future<void> playQueue(List<Track> tracks, {int startIndex = 0}) async {
    if (tracks.isEmpty) return;
    _tracks
      ..clear()
      ..addAll(tracks);
    _mediaItems = tracks.map(toMediaItem).toList();
    _source = ConcatenatingAudioSource(
      children: tracks
          .map((t) => AudioSource.uri(Uri.parse(t.streamUrl!), tag: toMediaItem(t)))
          .toList(),
    );
    queue.add(_mediaItems);
    await player.setAudioSource(_source!, initialIndex: startIndex.clamp(0, tracks.length - 1));
    mediaItem.add(_mediaItems[startIndex.clamp(0, tracks.length - 1)]);
    await play();
  }

  Future<void> playTrack(Track track) => playQueue([track]);

  Future<void> addToQueue(Track track) async {
    _tracks.add(track);
    final item = toMediaItem(track);
    _mediaItems = [..._mediaItems, item];
    queue.add(_mediaItems);
    await _source?.add(AudioSource.uri(Uri.parse(track.streamUrl!), tag: item));
  }

  Future<void> clearQueue() async {
    _tracks.clear();
    _mediaItems = [];
    _source = ConcatenatingAudioSource(children: []);
    queue.add(_mediaItems);
    await player.setAudioSource(_source!);
    await stop();
  }

  // --- Playback controls (overrides) ---------------------------------------

  @override
  Future<void> play() => player.play();

  @override
  Future<void> pause() => player.pause();

  @override
  Future<void> stop() => player.stop();

  @override
  Future<void> seek(Duration position) => player.seek(position);

  @override
  Future<void> skipToNext() async {
    if (player.hasNext) {
      await player.seekToNext();
    } else {
      await player.seek(Duration.zero, index: 0);
    }
  }

  @override
  Future<void> skipToPrevious() async {
    if (player.currentIndex != null && player.position > const Duration(seconds: 3)) {
      await player.seek(Duration.zero);
    } else if (player.hasPrevious) {
      await player.seekToPrevious();
    } else {
      await player.seek(Duration.zero);
    }
  }

  Future<void> toggleShuffle() async {
    final next = !shuffleState.value;
    await player.setShuffleModeEnabled(next);
    shuffleState.add(next);
  }

  Future<void> cycleRepeatMode() async {
    final order = [LoopMode.off, LoopMode.all, LoopMode.one];
    final next = order[(order.indexOf(repeatMode.value) + 1) % order.length];
    await player.setLoopMode(next);
    repeatMode.add(next);
  }

  // --- Internals -----------------------------------------------------------

  void _onPlaybackEvent(PlaybackEvent event) {
    final playing = player.playing;
    playbackState.add(
      PlaybackState(
        controls: [
          MediaControl.skipToPrevious,
          if (playing) MediaControl.pause else MediaControl.play,
          MediaControl.skipToNext,
        ],
        systemActions: const {
          MediaAction.seek,
          MediaAction.seekForward,
          MediaAction.seekBackward,
        },
        processingState: const {
          ProcessingState.idle: AudioProcessingState.idle,
          ProcessingState.loading: AudioProcessingState.loading,
          ProcessingState.buffering: AudioProcessingState.buffering,
          ProcessingState.ready: AudioProcessingState.ready,
          ProcessingState.completed: AudioProcessingState.completed,
        }[player.processingState]!,
        playing: playing,
        updatePosition: player.position,
        bufferedPosition: player.bufferedPosition,
        speed: player.speed,
        queueIndex: event.currentIndex ?? player.currentIndex ?? 0,
      ),
    );
  }

  static MediaItem toMediaItem(Track track) {
    return MediaItem(
      id: track.id,
      title: track.title,
      artist: track.artist,
      album: track.album,
      duration: track.duration,
      artUri: track.artworkUrl != null ? Uri.parse(track.artworkUrl!) : null,
      extras: {
        'sourceId': track.sourceId,
        'streamUrl': track.streamUrl,
        'origin': track.origin.name,
      },
    );
  }
}
