import 'dart:io';

import 'package:on_audio_query/on_audio_query.dart';
import 'package:permission_handler/permission_handler.dart';

import '../models/track.dart';

/// Сканирует аудиофайлы, хранящиеся на устройстве.
class LocalLibraryService {
  final OnAudioQuery _query = OnAudioQuery();

  Future<bool> ensurePermission() async {
    if (Platform.isAndroid) {
      final audio = await Permission.audio.request();
      if (audio.isGranted) return true;
      final storage = await Permission.storage.request();
      return storage.isGranted;
    }
    if (Platform.isIOS) {
      return _query.requestPermission();
    }
    return true;
  }

  Future<List<Track>> fetchTracks() async {
    final granted = await ensurePermission();
    if (!granted) return [];

    final songs = await _query.querySongs(
      sortType: SongSortType.TITLE,
      orderType: OrderType.ASC,
      uriType: UriType.EXTERNAL,
    );

    return songs
        .where((s) => (s.duration ?? 0) >= 1000)
        .map(
          (s) => Track(
            id: 'local_${s.id}',
            title: s.title?.isNotEmpty == true ? s.title! : 'Без названия',
            artist: s.artist?.isNotEmpty == true ? s.artist! : 'Неизвестный исполнитель',
            album: s.album ?? '',
            duration: s.duration != null ? Duration(milliseconds: s.duration!) : null,
            streamUrl: s.uri ?? s.data,
            sourceId: 'local',
            origin: TrackOrigin.local,
          ),
        )
        .where((t) => t.playable)
        .toList();
  }
}
