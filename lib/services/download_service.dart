import 'dart:io';

import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import '../models/track.dart';
import 'storage_service.dart';

/// Скачивание треков на устройство. На Android файл дополнительно
/// регистрируется в системной медиатеке через MediaStore.
class DownloadService {
  static const _channel = MethodChannel('com.aurora.music/media_store');

  Future<Track?> download(Track track) async {
    final url = track.streamUrl;
    if (url == null || url.isEmpty) return null;

    final dir = await getApplicationDocumentsDirectory();
    final musicDir = Directory('${dir.path}/music');
    await musicDir.create(recursive: true);
    final safeId = track.id.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    final file = File('${musicDir.path}/$safeId.mp3');

    final client = http.Client();
    try {
      final resp = await client.send(http.Request('GET', Uri.parse(url)));
      if (resp.statusCode != 200) return null;
      final sink = file.openWrite();
      await resp.stream.pipe(sink);
    } finally {
      client.close();
    }

    String? contentUri;
    if (Platform.isAndroid) {
      try {
        contentUri = await _channel.invokeMethod<String>('insertAudio', {
          'path': file.path,
          'title': track.title,
          'artist': track.artist,
          'album': track.album.isNotEmpty ? track.album : 'Aurora Music',
          'mime': 'audio/mpeg',
          'durationMs': track.duration?.inMilliseconds ?? 0,
        });
      } catch (_) {
        contentUri = null;
      }
    }

    final local = track.copyWith(
      id: 'dl_$safeId',
      streamUrl: contentUri ?? file.path,
      sourceId: 'local',
      origin: TrackOrigin.local,
    );
    await StorageService.instance.saveDownload(local);
    return local;
  }
}
