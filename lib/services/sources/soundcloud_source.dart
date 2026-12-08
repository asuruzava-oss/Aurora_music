import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/creds.dart';
import '../../models/track.dart';
import 'music_source.dart';

/// Поиск и стриминг через официальный API SoundCloud.
/// Ключ задаётся через --dart-define=SOUNDCLOUD_CLIENT_ID=...
class SoundCloudSource implements MusicSource {
  final http.Client _http;

  SoundCloudSource({http.Client? httpClient})
      : _http = httpClient ?? http.Client();

  static const _api = 'https://api.soundcloud.com';

  @override
  String get id => 'soundcloud';

  @override
  String get displayName => 'SoundCloud';

  @override
  String get description => 'Поиск и воспроизведение треков SoundCloud';

  @override
  bool get isConfigured => Creds.soundcloudClientId().isNotEmpty;

  @override
  Future<List<Track>> search(String query, {int limit = 20}) async {
    if (!isConfigured) return [];
    final uri = Uri.parse('$_api/tracks').replace(queryParameters: {
      'q': query,
      'client_id': Creds.soundcloudClientId(),
      'limit': '$limit',
    });
    final response = await _http.get(uri);
    if (response.statusCode != 200) return [];
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final items = (body['collection'] as List<dynamic>?) ?? const [];
    return items
        .where((e) => e['streamable'] == true)
        .map((e) => _toTrack(e as Map<String, dynamic>))
        .toList();
  }

  Track _toTrack(Map<String, dynamic> e) {
    final id = e['id'].toString();
    final artwork = e['artwork_url'] as String?;
    return Track(
      id: 'sc_$id',
      title: e['title'] as String? ?? 'Без названия',
      artist: (e['user'] as Map<String, dynamic>?)?['username'] as String? ??
          'SoundCloud',
      album: 'SoundCloud',
      duration: e['duration'] != null
          ? Duration(milliseconds: (e['duration'] as num).toInt())
          : null,
      artworkUrl: artwork?.replaceFirst('-large', '-t500x500'),
      streamUrl:
          '$_api/tracks/$id/stream?client_id=${Creds.soundcloudClientId()}',
      sourceId: 'soundcloud',
      origin: TrackOrigin.online,
      extras: {'permalink': e['permalink_url']},
    );
  }

  @override
  Future<String?> resolveStreamUrl(Track track) async => track.streamUrl;
}
