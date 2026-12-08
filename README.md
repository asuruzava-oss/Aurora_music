# Aurora Music

Мобильное приложение на Flutter для прослушивания музыки:

- **локально** — сканирует аудиофайлы на устройстве и воспроизводит их;
- **онлайн** — единый поиск по нескольким источникам через их официальные API:
  - **SoundCloud** — поиск и прямое воспроизведение потоков;
  - **Spotify** — поиск по каталогу (Web API); воспроизведение аудио в Spotify разрешено только через официальный SDK и Premium-аккаунт, поэтому адаптер отдаёт метаданные и preview URL;
  - **YouTube Music** — поиск через YouTube Data API v3; поток для воспроизведения должен предоставлять владелец приложения (свой бэкенд/резолвер передаётся в конструктор `YouTubeMusicSource`);
  - **Интернет-радио** — пользовательские станции по прямому URL потока.

Возможности: очередь воспроизведения, shuffle/repeat, фоновое воспроизведение с уведомлением и кнопками на экране блокировки (audio_service + just_audio), плейлисты, избранное, мини-плеер, «Сейчас играет».

## Запуск

```bash
flutter pub get
flutter run \
  --dart-define=SOUNDCLOUD_CLIENT_ID=ваш_client_id \
  --dart-define=SPOTIFY_ACCESS_TOKEN=ваш_oauth_token \
  --dart-define=YOUTUBE_API_KEY=ваш_api_key
```

Ключи не обязательны: незаданные источники просто покажутся «не настроенными» в настройках. Секреты не хранятся в коде и не коммитятся (см. `.gitignore`).

## Получение ключей

- **SoundCloud**: зарегистрируйте приложение на [soundcloud.com/you/apps](https://soundcloud.com/you/apps) — `client_id`.
- **Spotify**: создайте приложение в [developer.spotify.com/dashboard](https://developer.spotify.com/dashboard), получите OAuth access token (scope `streaming user-read-email` для SDK; для поиска достаточно `user-read-private`).
- **YouTube**: создайте проект в Google Cloud Console и включите YouTube Data API v3.

## Архитектура

```
lib/
  models/            Track, Playlist (JSON-сериализация)
  core/              тема, форматирование, Env (dart-define)
  services/
    storage_service.dart      Hive: плейлисты, избранное, радио
    local_library_service.dart  сканер локальных аудио (on_audio_query)
    audio_handler.dart        just_audio + audio_service (фон, медиасессия)
    sources/                  MusicSource-интерфейс + адаптеры
  providers/         Riverpod: плеер, библиотека, поиск, плейлисты
  ui/                поиск, библиотека, плейлисты, now playing, настройки
```

## Правовая оговорка

Приложение использует только официальные API источников. Воспроизведение контента должно соответствовать условиям соответствующего сервиса; владелец приложения сам подключает лицензионные механизмы потоковой передачи там, где API их требует.

## APK
Release-APK собирается автоматически через GitHub Actions (workflow `Build release APK`) и публикуется в [Releases](https://github.com/asuruzava-oss/aurora_music/releases).

## Новые возможности

- **Скачивание музыки на устройство**: меню трека → «Скачать на устройство». Файл сохраняется локально и на Android регистрируется в системной медиатеке (MediaStore, папка Music/Aurora). Скачанные треки — во вкладке «Библиотека → Загрузки».
- **Источник без ключа**: Internet Archive (archive.org) — поиск и воспроизведение свободных аудио через публичный API, ключ не требуется.
- **Свои API-ключи в приложении**: Настройки → «Ваши API-ключи» — SoundCloud client_id, Spotify token, YouTube API key вводятся вручную и хранятся только локально (Hive); --dart-define больше не обязателен.
