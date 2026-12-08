import '../../models/track.dart';

/// Единый интерфейс онлайн/локального источника музыки.
/// Каждый адаптер (SoundCloud, Spotify, ...) реализует поиск и получение
/// потока для воспроизведения.
abstract class MusicSource {
  String get id;
  String get displayName;
  String get description;

  /// Готов ли источник к работе (например, задан ли API-ключ).
  bool get isConfigured;

  Future<List<Track>> search(String query, {int limit = 20});

  /// Возвращает URL потока для воспроизведения или null, если трек
  /// нельзя воспроизводить напрямую этим источником.
  Future<String?> resolveStreamUrl(Track track);
}
