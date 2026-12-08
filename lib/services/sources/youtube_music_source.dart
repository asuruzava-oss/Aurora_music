import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/creds.dart';
import '../../models/track.dart';
import 'music_source.dart';

/// Поиск по YouTube Music через официальный YouTube Data API v3
/// (--dart-define=YOUTUBE_API_KEY=...).
///
/// Воспроизведение аудио YouTube в стороннем приложении правилами сервиса
/// не предусмотрено: извлечение потока должно выполняться на стороне
/// владельца приложения (свой бэкенд/лицензионный сервис). Поэтому здесь
/// реализован поиск, а resolveStreamUrl отдаёт поток только если владелец
/// передал свой резолвер через конструктор.
typedef StreamUrlResolver = Future<String?> Function(String videoId);

class YouTubeMusicSource implements MusicSource {
  final http.Client _http;
  final StreamUrlResolver? _streamResolver;

  YouTubeMusicSource({http.Client? httpClient, StreamUrlResolver? streamResolver})
      : _http = httpClient ?? http.Client(),
        _streamResolver = streamResolver;

  static const _api = 'https://www.googleapis.com/youtube/v3';

  @override
  String get id => 'youtube_music';

  @override
  String get displayName => 'YouTube Music';

  @override
  String get description => 'Поиск по каталогу YouTube Music (YouTube Data API)';

  @override
  bool get isConfigured => Creds.youtubeApiKey().isNotEmpty;

  @override
  Future<List<Track>> search(String query, {int limit = 20}) async {
    if (!isConfigured) return [];
    final uri = Uri.parse('$_api/search').replace(queryParameters: {
      'part': 'snippet',
      'type': 'video',
      'maxResults': '$limit',
      'q': query,
      'key': Creds.youtubeApiKey(),
    });
    final response = await _http.get(uri);
    if (response.statusCode != 200) return [];
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final items = (body['items'] as List<dynamic>?) ?? const [];
    return items
        .map((e) => _toTrack(e as Map<String, dynamic>))
        .where((t) => t.extras['videoId'] != null)
        .toList();
  }

  Track _toTrack(Map<String, dynamic> e) {
    final id = e['id'] as Map<String, dynamic>;
    final snippet = e['snippet'] as Map<String, dynamic>;
    final thumbs = (snippet['thumbnails'] as Map<String, dynamic>?) ?? {};
    final thumb = (thumbs['medium'] ?? thumbs['default']) as Map<String, dynamic>?;
    final videoId = id['videoId'] as String?;
    return Track(
      id: 'yt_${videoId ?? e.hashCode}',
      title: snippet['title'] as String? ?? 'Без названия',
      artist: snippet['channelTitle'] as String? ?? 'YouTube Music',
      album: 'YouTube Music',
      artworkUrl: thumb?['url'] as String?,
      streamUrl: null,
      sourceId: 'youtube_music',
      origin: TrackOrigin.online,
      extras: {'videoId': videoId},
    );
  }

  @override
  Future<String?> resolveStreamUrl(Track track) async {
    final videoId = track.extras['videoId'] as String?;
    final resolver = _streamResolver;
    if (videoId == null || resolver == null) return null;
    return resolver(videoId);
  }
}
