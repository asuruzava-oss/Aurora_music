import '../services/storage_service.dart';
import 'env.dart';

/// Учётные данные источников: сначала локально сохранённые в приложении
/// (экран настроек), затем — из --dart-define.
class Creds {
  static String _get(String key, String fallback) {
    final v = StorageService.instance.getCredential(key);
    return (v != null && v.isNotEmpty) ? v : fallback;
  }

  static String soundcloudClientId() =>
      _get('soundcloud_client_id', Env.soundcloudClientId);

  static String spotifyAccessToken() =>
      _get('spotify_access_token', Env.spotifyAccessToken);

  static String youtubeApiKey() => _get('youtube_api_key', Env.youtubeApiKey);
}
