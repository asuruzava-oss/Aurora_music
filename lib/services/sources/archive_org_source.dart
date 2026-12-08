import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../models/track.dart';
import 'music_source.dart';

/// Internet Archive — ключевой источник не требуется (публичный API).
/// Свободно распространяемые аудио: музыка, подкасты, аудиокниги.
class ArchiveOrgSource implements MusicSource {
  final http.Client _http;

  ArchiveOrgSource({http.Client? httpClient})
      : _http = httpClient ?? http.Client();

  static const _api = 'https://archive.org';

  @override
  String get id => 'archive_org';

  @override
  String get displayName => 'Internet Archive';

  @override
  String get description => 'Свободные аудиоархивы, ключ не нужен';

  @override
  bool get isConfigured => true;

  @override
  Future<List<Track>> search(String query, {int limit = 20}) async {
    final q = query.trim().isEmpty ? 'collection:audio' : 'mediatype:audio AND ($query)';
    final uri = Uri.parse('$_api/advancedsearch.php').replace(queryParameters: {
      'q': q,
      'fl[]': 'identifier,title,creator',
      'rows': '$limit',
      'page': '1',
      'output': 'json',
    });
    final resp = await _http.get(uri);
    if (resp.statusCode != 200) return [];
    final body = jsonDecode(resp.body) as Map<String, dynamic>;
    final docs =
        ((body['response'] as Map<String, dynamic>)['docs'] as List<dynamic>?)
                ?? const [];
    return docs
        .map((d) => _toTrack(d as Map<String, dynamic>))
        .where((t) => t.extras['identifier'] != null)
        .toList();
  }

  Track _toTrack(Map<String, dynamic> d) {
    final identifier = d['identifier'] as String;
    final creator = d['creator'];
    return Track(
      id: 'ia_$identifier',
      title: d['title'] as String? ?? identifier,
      artist: creator is List
          ? creator.join(', ')
          : (creator as String? ?? 'Internet Archive'),
      album: 'Internet Archive',
      artworkUrl: '$_api/services/img/$identifier',
      streamUrl: null,
      sourceId: 'archive_org',
      origin: TrackOrigin.online,
      extras: {'identifier': identifier},
    );
  }

  @override
  Future<String?> resolveStreamUrl(Track track) async {
    final identifier = track.extras['identifier'] as String?;
    if (identifier == null) return null;
    final resp = await _http.get(Uri.parse('$_api/metadata/$identifier'));
    if (resp.statusCode != 200) return null;
    final body = jsonDecode(resp.body) as Map<String, dynamic>;
    final files = (body['files'] as List<dynamic>?) ?? const [];
    for (final f in files) {
      final name = (f as Map<String, dynamic>)['name'] as String? ?? '';
      if (name.endsWith('.mp3')) {
        return '$_api/download/$identifier/${Uri.encodeComponent(name)}';
      }
    }
    for (final f in files) {
      final name = (f as Map<String, dynamic>)['name'] as String? ?? '';
      if (name.endsWith('.ogg') || name.endsWith('.flac')) {
        return '$_api/download/$identifier/${Uri.encodeComponent(name)}';
      }
    }
    return null;
  }
}
