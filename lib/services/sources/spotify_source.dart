import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/creds.dart';
import '../../models/track.dart';
import 'music_source.dart';

/// Метаданные и поиск через Spotify Web API (нужен OAuth access token,
/// --dart-define=SPOTIFY_ACCESS_TOKEN=...).
///
/// Важно: потоковое воспроизведение Spotify разрешено только через
/// официальный Spotify SDK и только для Premium-аккаунтов. Этот адаптер
/// отдаёт метаданные треков; чтобы играть их, подключите Spotify SDK
/// (или свой бэкенд) и реализуйте resolveStreamUrl.
class SpotifySource implements MusicSource {
  final http.Client _http;

  SpotifySource({http.Client? httpClient})
      : _http = httpClient ?? http.Client();

  static const _api = 'https://api.spotify.com/v1';

  @override
  String get id => 'spotify';

  @override
  String get displayName => 'Spotify';

  @override
  String get description =>
      'Поиск по каталогу Spotify (воспроизведение — через Spotify SDK с Premium)';

  @override
  bool get isConfigured => Creds.spotifyAccessToken().isNotEmpty;

  Map<String, String> get _headers => {
        'Authorization': 'Bearer ${Creds.spotifyAccessToken()}',
      };

  @override
  Future<List<Track>> search(String query, {int limit = 20}) async {
    if (!isConfigured) return [];
    final uri = Uri.parse('$_api/search').replace(queryParameters: {
      'q': query,
      'type': 'track',
      'limit': '$limit',
    });
    final response = await _http.get(uri, headers: _headers);
    if (response.statusCode != 200) return [];
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final items =
        ((body['tracks'] as Map<String, dynamic>?)?['items'] as List<dynamic>?) ??
            const [];
    return items.map((e) => _toTrack(e as Map<String, dynamic>)).toList();
  }

  Track _toTrack(Map<String, dynamic> e) {
    final album = e['album'] as Map<String, dynamic>?;
    final images = (album?['images'] as List<dynamic>?) ?? const [];
    final artists = (e['artists'] as List<dynamic>?) ?? const [];
    return Track(
      id: 'sp_${e['id']}',
      title: e['name'] as String? ?? 'Без названия',
      artist: artists.isNotEmpty
          ? (artists.first as Map<String, dynamic>)['name'] as String
          : 'Spotify',
      album: album?['name'] as String? ?? '',
      duration: e['duration_ms'] != null
          ? Duration(milliseconds: (e['duration_ms'] as num).toInt())
          : null,
      artworkUrl: images.isNotEmpty
          ? (images.first as Map<String, dynamic>)['url'] as String?
          : null,
      streamUrl: null,
      sourceId: 'spotify',
      origin: TrackOrigin.online,
      extras: {
        'spotifyId': e['id'],
        'previewUrl': e['preview_url'],
        'uri': e['uri'],
      },
    );
  }

  @override
  Future<String?> resolveStreamUrl(Track track) async {
    final preview = track.extras['previewUrl'] as String?;
    return preview?.isNotEmpty == true ? preview : null;
  }
}
