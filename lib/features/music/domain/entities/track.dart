import 'package:equatable/equatable.dart';

enum TrackSource { online, offline }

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
  });

  final String id;
  final String title;
  final String artist;
  final Duration duration;
  final String? thumbnailUrl;
  final String? localPath;
  final String? streamUrl;
  final TrackSource source;

  Track copyWith({
    String? id,
    String? title,
    String? artist,
    Duration? duration,
    String? thumbnailUrl,
    String? localPath,
    String? streamUrl,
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
      source: source ?? this.source,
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
        source,
      ];
}
