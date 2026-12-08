import 'package:http/http.dart' as http;

import '../../models/track.dart';
import '../local_library_service.dart';
import '../storage_service.dart';
import 'local_source.dart';
import 'music_source.dart';
import 'radio_source.dart';
import 'soundcloud_source.dart';
import 'spotify_source.dart';
import 'youtube_music_source.dart';
import 'archive_org_source.dart';

/// Реестр всех доступных источников музыки.
class SourceRegistry {
  final List<MusicSource> sources;

  SourceRegistry({http.Client? client})
      : sources = [
          LocalSource(LocalLibraryService()),
          RadioSource(StorageService.instance),
          ArchiveOrgSource(httpClient: client),
          SoundCloudSource(httpClient: client),
          SpotifySource(httpClient: client),
          YouTubeMusicSource(httpClient: client),
        ];

  MusicSource byId(String id) =>
      sources.firstWhere((s) => s.id == id, orElse: () => sources.first);

  /// Поиск по всем источникам параллельно; ошибки одного источника
  /// не роняют остальные.
  Future<Map<String, List<Track>>> searchAll(String query) async {
    final results = await Future.wait(
      sources.map((s) async {
        try {
          return MapEntry(s.id, await s.search(query));
        } catch (_) {
          return MapEntry(s.id, <Track>[]);
        }
      }),
    );
    return Map.fromEntries(results);
  }
}
