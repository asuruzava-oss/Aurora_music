import 'dart:io';

import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';

import '../models/track.dart';

/// Сканирует аудиофайлы устройства через нативный MethodChannel
/// (MediaStore на Android, см. MainActivity.kt).
class LocalLibraryService {
  static const _channel = MethodChannel('com.aurora.music/audio_query');

  Future<bool> ensurePermission() async {
    if (Platform.isAndroid) {
      final audio = await Permission.audio.request();
      if (audio.isGranted) return true;
      final storage = await Permission.storage.request();
      return storage.isGranted;
    }
    return true;
  }

  Future<List<Track>> fetchTracks() async {
    if (!Platform.isAndroid) return [];
    final granted = await ensurePermission();
    if (!granted) return [];

    final raw =
        await _channel.invokeListMethod<Map<dynamic, dynamic>>('querySongs') ??
            const [];

    return raw
        .map(
          (m) => Track(
            id: 'local_${m['id']}',
            title: (m['title'] as String?)?.isNotEmpty == true
                ? m['title'] as String
                : 'Без названия',
            artist: (m['artist'] as String?)?.isNotEmpty == true
                ? m['artist'] as String
                : 'Неизвестный исполнитель',
            album: m['album'] as String? ?? '',
            duration: m['duration'] != null
                ? Duration(milliseconds: (m['duration'] as num).toInt())
                : null,
            streamUrl: (m['uri'] as String?) ?? (m['data'] as String?),
            sourceId: 'local',
            origin: TrackOrigin.local,
          ),
        )
        .where((t) => t.playable)
        .toList();
  }
}
