import 'package:equatable/equatable.dart';

import 'track.dart';

class Playlist extends Equatable {
  const Playlist({
    required this.id,
    required this.name,
    this.tracks = const [],
    this.createdAt,
  });

  final String id;
  final String name;
  final List<Track> tracks;
  final DateTime? createdAt;

  Playlist copyWith({
    String? id,
    String? name,
    List<Track>? tracks,
    DateTime? createdAt,
  }) {
    return Playlist(
      id: id ?? this.id,
      name: name ?? this.name,
      tracks: tracks ?? this.tracks,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'createdAt': createdAt?.toIso8601String(),
      'tracks': tracks.map((track) => track.toMap()).toList(),
    };
  }

  factory Playlist.fromMap(Map<String, dynamic> map) {
    final tracks = (map['tracks'] as List<dynamic>? ?? const [])
        .whereType<Map>()
        .map((raw) => Track.fromMap(Map<String, dynamic>.from(raw)))
        .toList();

    return Playlist(
      id: map['id'] as String,
      name: map['name'] as String? ?? 'Untitled Playlist',
      tracks: tracks,
      createdAt: map['createdAt'] == null
          ? null
          : DateTime.tryParse(map['createdAt'] as String),
    );
  }

  @override
  List<Object?> get props => [id, name, tracks, createdAt];
}
