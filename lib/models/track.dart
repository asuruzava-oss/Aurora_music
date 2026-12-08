enum TrackOrigin { local, online }

class Track {
  final String id;
  final String title;
  final String artist;
  final String album;
  final Duration? duration;
  final String? artworkUrl;
  final String? streamUrl;
  final String sourceId;
  final TrackOrigin origin;
  final Map<String, dynamic> extras;

  const Track({
    required this.id,
    required this.title,
    required this.artist,
    this.album = '',
    this.duration,
    this.artworkUrl,
    this.streamUrl,
    required this.sourceId,
    required this.origin,
    this.extras = const {},
  });

  bool get playable => streamUrl != null && streamUrl!.isNotEmpty;

  Track copyWith({
    String? id,
    String? title,
    String? artist,
    String? album,
    Duration? duration,
    String? artworkUrl,
    String? streamUrl,
    String? sourceId,
    TrackOrigin? origin,
    Map<String, dynamic>? extras,
  }) {
    return Track(
      id: id ?? this.id,
      title: title ?? this.title,
      artist: artist ?? this.artist,
      album: album ?? this.album,
      duration: duration ?? this.duration,
      artworkUrl: artworkUrl ?? this.artworkUrl,
      streamUrl: streamUrl ?? this.streamUrl,
      sourceId: sourceId ?? this.sourceId,
      origin: origin ?? this.origin,
      extras: extras ?? this.extras,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'artist': artist,
        'album': album,
        'durationMs': duration?.inMilliseconds,
        'artworkUrl': artworkUrl,
        'streamUrl': streamUrl,
        'sourceId': sourceId,
        'origin': origin.name,
        'extras': extras,
      };

  factory Track.fromJson(Map<String, dynamic> json) {
    return Track(
      id: json['id'] as String,
      title: json['title'] as String? ?? 'Без названия',
      artist: json['artist'] as String? ?? 'Неизвестный исполнитель',
      album: json['album'] as String? ?? '',
      duration: json['durationMs'] != null
          ? Duration(milliseconds: (json['durationMs'] as num).toInt())
          : null,
      artworkUrl: json['artworkUrl'] as String?,
      streamUrl: json['streamUrl'] as String?,
      sourceId: json['sourceId'] as String? ?? 'unknown',
      origin: TrackOrigin.values.firstWhere(
        (o) => o.name == json['origin'],
        orElse: () => TrackOrigin.local,
      ),
      extras: (json['extras'] as Map<String, dynamic>?)?.map(
            (k, v) => MapEntry(k, v),
          ) ??
          const {},
    );
  }
}
