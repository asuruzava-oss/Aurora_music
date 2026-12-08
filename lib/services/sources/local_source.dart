import '../../models/track.dart';
import '../local_library_service.dart';
import 'music_source.dart';

class LocalSource implements MusicSource {
  final LocalLibraryService _library;

  LocalSource(this._library);

  @override
  String get id => 'local';

  @override
  String get displayName => 'На устройстве';

  @override
  String get description => 'Аудиофайлы, хранящиеся на этом устройстве';

  @override
  bool get isConfigured => true;

  Future<List<Track>> _all() => _library.fetchTracks();

  @override
  Future<List<Track>> search(String query, {int limit = 20}) async {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return _all();
    final all = await _all();
    return all
        .where((t) =>
            t.title.toLowerCase().contains(q) ||
            t.artist.toLowerCase().contains(q) ||
            t.album.toLowerCase().contains(q))
        .take(limit * 5)
        .toList();
  }

  @override
  Future<String?> resolveStreamUrl(Track track) async => track.streamUrl;
}
