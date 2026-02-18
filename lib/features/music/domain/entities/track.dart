import 'package:equatable/equatable.dart';

enum TrackSource { online, device, downloaded }

class Track extends Equatable {
  const Track({
    required this.id,
    required this.title,
    required this.artist,
    required this.source,
    this.duration = Duration.zero,
    this.thumbnailUrl,
    this.localPath,
    this.streamUrl,
    this.album,
    this.downloadedAt,
  });

  final String id;
  final String title;
  final String artist;
  final Duration duration;
  final String? thumbnailUrl;
  final String? localPath;
  final String? streamUrl;
  final String? album;
  final DateTime? downloadedAt;
  final TrackSource source;

  bool get isPlayableOffline =>
      source != TrackSource.online && (localPath?.isNotEmpty ?? false);

  Track copyWith({
    String? id,
    String? title,
    String? artist,
    Duration? duration,
    String? thumbnailUrl,
    String? localPath,
    String? streamUrl,
    String? album,
    DateTime? downloadedAt,
    TrackSource? source,
  }) {
    return Track(
      id: id ?? this.id,
      title: title ?? this.title,
      artist: artist ?? this.artist,
      duration: duration ?? this.duration,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      localPath: localPath ?? this.localPath,
      streamUrl: streamUrl ?? this.streamUrl,
      album: album ?? this.album,
      downloadedAt: downloadedAt ?? this.downloadedAt,
      source: source ?? this.source,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'artist': artist,
      'durationMs': duration.inMilliseconds,
      'thumbnailUrl': thumbnailUrl,
      'localPath': localPath,
      'streamUrl': streamUrl,
      'album': album,
      'downloadedAt': downloadedAt?.toIso8601String(),
      'source': source.name,
    };
  }

  factory Track.fromMap(Map<String, dynamic> map) {
    return Track(
      id: map['id'] as String,
      title: map['title'] as String? ?? 'Unknown title',
      artist: map['artist'] as String? ?? 'Unknown artist',
      duration: Duration(milliseconds: map['durationMs'] as int? ?? 0),
      thumbnailUrl: map['thumbnailUrl'] as String?,
      localPath: map['localPath'] as String?,
      streamUrl: map['streamUrl'] as String?,
      album: map['album'] as String?,
      downloadedAt: map['downloadedAt'] == null
          ? null
          : DateTime.tryParse(map['downloadedAt'] as String),
      source: _sourceFromName(map['source'] as String?),
    );
  }

  static TrackSource _sourceFromName(String? value) {
    return TrackSource.values.firstWhere(
      (source) => source.name == value,
      orElse: () => TrackSource.online,
    );
  }

  @override
  List<Object?> get props => [
    id,
    title,
    artist,
    duration,
    thumbnailUrl,
    localPath,
    streamUrl,
    album,
    downloadedAt,
    source,
  ];
}
