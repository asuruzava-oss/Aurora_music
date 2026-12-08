import 'package:aurora_music/models/track.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Track JSON roundtrip сохраняет все поля', () {
    final track = Track(
      id: 'local_1',
      title: 'Песня',
      artist: 'Исполнитель',
      album: 'Альбом',
      duration: const Duration(minutes: 3, seconds: 24),
      artworkUrl: 'https://example.com/art.jpg',
      streamUrl: 'file:///music/song.mp3',
      sourceId: 'local',
      origin: TrackOrigin.local,
      extras: {'bitrate': 320},
    );

    final restored = Track.fromJson(track.toJson());

    expect(restored.id, track.id);
    expect(restored.title, track.title);
    expect(restored.artist, track.artist);
    expect(restored.album, track.album);
    expect(restored.duration, track.duration);
    expect(restored.artworkUrl, track.artworkUrl);
    expect(restored.streamUrl, track.streamUrl);
    expect(restored.sourceId, track.sourceId);
    expect(restored.origin, TrackOrigin.local);
    expect(restored.extras['bitrate'], 320);
    expect(restored.playable, isTrue);
  });

  test('Track.playable false без streamUrl', () {
    const track = Track(
      id: 'sp_1',
      title: 't',
      artist: 'a',
      sourceId: 'spotify',
      origin: TrackOrigin.online,
    );
    expect(track.playable, isFalse);
  });
}
