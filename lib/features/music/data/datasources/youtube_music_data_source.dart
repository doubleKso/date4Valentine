import 'package:youtube_explode_dart/youtube_explode_dart.dart';

import '../../domain/entities/track.dart';

class YouTubeMusicDataSource {
  YouTubeMusicDataSource(this._youtubeExplode);

  final YoutubeExplode _youtubeExplode;

  Future<List<Track>> searchTracks(String query) async {
    final searchResults = await _youtubeExplode.search.search(query);

    return searchResults.take(25).map((video) {
      final hasMusicMetadata = video.musicData.isNotEmpty;
      final metadata = hasMusicMetadata ? video.musicData.first : null;

      return Track(
        id: video.id.value,
        title: metadata?.song?.trim().isNotEmpty == true
            ? metadata!.song!
            : video.title,
        artist: metadata?.artist?.trim().isNotEmpty == true
            ? metadata!.artist!
            : video.author,
        duration: video.duration ?? Duration.zero,
        thumbnailUrl:
            metadata?.image?.toString() ?? video.thumbnails.highResUrl,
        album: metadata?.album,
        source: TrackSource.online,
      );
    }).toList();
  }

  Future<String?> resolvePlayableUrl(String videoId) async {
    final streamInfo = await getHighestBitrateAudioStream(videoId);
    return streamInfo?.url.toString();
  }

  Future<AudioOnlyStreamInfo?> getHighestBitrateAudioStream(
    String videoId,
  ) async {
    final manifest = await _youtubeExplode.videos.streamsClient.getManifest(
      videoId,
    );

    if (manifest.audioOnly.isEmpty) {
      return null;
    }

    // Prefer MP4/AAC-like streams for wider playback compatibility (especially iOS),
    // then fallback to any available high bitrate stream.
    final preferredStreams = manifest.audioOnly.where(
      (stream) => stream.container.name.toLowerCase() == 'mp4',
    );

    if (preferredStreams.isNotEmpty) {
      return preferredStreams.withHighestBitrate();
    }

    return manifest.audioOnly.withHighestBitrate();
  }

  Stream<List<int>> getAudioStream(AudioOnlyStreamInfo streamInfo) {
    return _youtubeExplode.videos.streamsClient.get(streamInfo);
  }
}
