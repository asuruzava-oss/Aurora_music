/// Ключи передаются через --dart-define при запуске/сборке, чтобы
/// секреты не попадали в репозиторий.
class Env {
  static const soundcloudClientId =
      String.fromEnvironment('SOUNDCLOUD_CLIENT_ID');
  static const spotifyAccessToken =
      String.fromEnvironment('SPOTIFY_ACCESS_TOKEN');
  static const youtubeApiKey = String.fromEnvironment('YOUTUBE_API_KEY');
}
