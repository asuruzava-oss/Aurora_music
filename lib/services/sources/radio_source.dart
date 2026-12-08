import '../../models/track.dart';
import '../storage_service.dart';
import 'music_source.dart';

/// Пользовательские интернет-радиостанции (прямые потоки по URL).
class RadioSource implements MusicSource {
  final StorageService _storage;

  RadioSource(this._storage);

  @override
  String get id => 'radio';

  @override
  String get displayName => 'Радио';

  @override
  String get description => 'Ваши интернет-радиостанции (прямые потоки)';

  @override
  bool get isConfigured => true;

  @override
  Future<List<Track>> search(String query, {int limit = 20}) async {
    final q = query.trim().toLowerCase();
    final stations = _storage.getRadioStations();
    if (q.isEmpty) return stations;
    return stations
        .where((t) => t.title.toLowerCase().contains(q))
        .take(limit)
        .toList();
  }

  @override
  Future<String?> resolveStreamUrl(Track track) async => track.streamUrl;
}
