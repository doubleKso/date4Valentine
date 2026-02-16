import 'package:youtube_explode_dart/youtube_explode_dart.dart';

import '../../domain/entities/track.dart';

class YouTubeMusicDataSource {
  YouTubeMusicDataSource(this._youtubeExplode);

  final YoutubeExplode _youtubeExplode;

  Future<List<Track>> searchTracks(String query) async {
    final searchResults = await _youtubeExplode.search.search(query);

    return searchResults.take(20).map((video) {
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
        thumbnailUrl: metadata?.image?.toString() ?? video.thumbnails.highResUrl,
        source: TrackSource.online,
      );
    }).toList();
  }

  Future<String?> resolvePlayableUrl(String videoId) async {
    final manifest =
        await _youtubeExplode.videos.streamsClient.getManifest(videoId);

    if (manifest.audioOnly.isEmpty) {
      return null;
    }

    final streamInfo = manifest.audioOnly.withHighestBitrate();
    return streamInfo.url.toString();
  }
}
