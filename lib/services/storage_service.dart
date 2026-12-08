import 'package:hive_flutter/hive_flutter.dart';

import '../models/playlist.dart';
import '../models/track.dart';

/// Локальное персистентное хранилище (плейлисты, избранное, радио-станции).
/// Всё хранится как JSON-maps, чтобы не требовался codegen.
class StorageService {
  static const _playlistsBox = 'playlists';
  static const _favoritesBox = 'favorites';
  static const _radioBox = 'radio_stations';
  static const _credsBox = 'credentials';
  static const _downloadsBox = 'downloads';

  static StorageService? _instance;
  static StorageService get instance => _instance ??= StorageService._();

  StorageService._();

  Future<void> init() async {
    await Hive.initFlutter();
    await Future.wait([
      Hive.openBox(_playlistsBox),
      Hive.openBox(_favoritesBox),
      Hive.openBox(_radioBox),
      Hive.openBox(_credsBox),
      Hive.openBox(_downloadsBox),
    ]);
  }

  Box get _playlists => Hive.box(_playlistsBox);
  Box get _favorites => Hive.box(_favoritesBox);
  Box get _radio => Hive.box(_radioBox);
  Box get _creds => Hive.box(_credsBox);
  Box get _downloads => Hive.box(_downloadsBox);

  // --- Playlists -----------------------------------------------------------

  List<Playlist> getPlaylists() {
    return _playlists.values
        .map((e) => Playlist.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList()
      ..sort((a, b) => a.name.compareTo(b.name));
  }

  Future<void> savePlaylist(Playlist playlist) async {
    await _playlists.put(playlist.id, playlist.toJson());
  }

  Future<void> deletePlaylist(String id) => _playlists.delete(id);

  // --- Favorites -----------------------------------------------------------

  List<Track> getFavorites() {
    return _favorites.values
        .map((e) => Track.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  bool isFavorite(String trackId) => _favorites.containsKey(trackId);

  Future<void> toggleFavorite(Track track) async {
    if (_favorites.containsKey(track.id)) {
      await _favorites.delete(track.id);
    } else {
      await _favorites.put(track.id, track.toJson());
    }
  }

  // --- Radio stations ------------------------------------------------------

  List<Track> getRadioStations() {
    return _radio.values
        .map((e) => Track.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<void> addRadioStation({required String name, required String url}) async {
    final track = Track(
      id: 'radio_${Uri.encodeComponent(url)}',
      title: name,
      artist: 'Интернет-радио',
      streamUrl: url,
      sourceId: 'radio',
      origin: TrackOrigin.online,
    );
    await _radio.put(track.id, track.toJson());
  }

  Future<void> removeRadioStation(String id) => _radio.delete(id);

  // --- API credentials (вводятся в настройках, хранятся локально) ---------

  String? getCredential(String key) => _creds.get(key) as String?;

  Future<void> setCredential(String key, String value) async {
    if (value.trim().isEmpty) {
      await _creds.delete(key);
    } else {
      await _creds.put(key, value.trim());
    }
  }

  // --- Downloads -----------------------------------------------------------

  List<Track> getDownloads() {
    return _downloads.values
        .map((e) => Track.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<void> saveDownload(Track track) => _downloads.put(track.id, track.toJson());

  Future<void> removeDownload(String id) => _downloads.delete(id);
}
