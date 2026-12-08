import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../models/playlist.dart';
import '../models/track.dart';
import 'source_provider.dart';

class PlaylistsNotifier extends Notifier<List<Playlist>> {
  @override
  List<Playlist> build() {
    return ref.watch(storageProvider).getPlaylists();
  }

  Future<void> create(String name) async {
    final playlist = Playlist(id: const Uuid().v4(), name: name.trim());
    await ref.read(storageProvider).savePlaylist(playlist);
    _reload();
  }

  Future<void> delete(String id) async {
    await ref.read(storageProvider).deletePlaylist(id);
    _reload();
  }

  Future<void> addTrack(String playlistId, Track track) async {
    final playlists = ref.read(storageProvider).getPlaylists();
    final index = playlists.indexWhere((p) => p.id == playlistId);
    if (index == -1) return;
    final updated = playlists[index].copyWith(
      tracks: [...playlists[index].tracks, track],
    );
    await ref.read(storageProvider).savePlaylist(updated);
    _reload();
  }

  Future<void> removeTrack(String playlistId, String trackId) async {
    final playlists = ref.read(storageProvider).getPlaylists();
    final index = playlists.indexWhere((p) => p.id == playlistId);
    if (index == -1) return;
    final updated = playlists[index].copyWith(
      tracks: playlists[index].tracks.where((t) => t.id != trackId).toList(),
    );
    await ref.read(storageProvider).savePlaylist(updated);
    _reload();
  }

  void _reload() {
    state = ref.read(storageProvider).getPlaylists();
  }
}

final playlistsProvider =
    NotifierProvider<PlaylistsNotifier, List<Playlist>>(
  PlaylistsNotifier.new,
);
