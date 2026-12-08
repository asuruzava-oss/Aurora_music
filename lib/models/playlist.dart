import 'track.dart';

class Playlist {
  final String id;
  final String name;
  final List<Track> tracks;

  const Playlist({
    required this.id,
    required this.name,
    this.tracks = const [],
  });

  Playlist copyWith({String? name, List<Track>? tracks}) {
    return Playlist(
      id: id,
      name: name ?? this.name,
      tracks: tracks ?? this.tracks,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'tracks': tracks.map((t) => t.toJson()).toList(),
      };

  factory Playlist.fromJson(Map<String, dynamic> json) {
    return Playlist(
      id: json['id'] as String,
      name: json['name'] as String? ?? 'Плейлист',
      tracks: ((json['tracks'] as List<dynamic>?) ?? [])
          .map((t) => Track.fromJson(t as Map<String, dynamic>))
          .toList(),
    );
  }
}
