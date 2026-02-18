import '../entities/playlist.dart';
import '../entities/track.dart';

abstract class MusicRepository {
  Future<List<Track>> searchOnlineTracks(String query);

  Future<List<Track>> getOfflineTracks();

  Future<String?> resolveOnlineTrackUrl(String videoId);

  Future<Track> downloadOnlineTrackAsHiResMp3(
    Track track, {
    void Function(double progress)? onProgress,
  });

  Future<List<Track>> getDownloadedTracks();

  Future<List<Track>> getFavoriteTracks();

  Future<void> toggleFavoriteTrack(Track track);

  Future<List<Playlist>> getPlaylists();

  Future<void> createPlaylist(String name);

  Future<void> addTrackToPlaylist({
    required String playlistId,
    required Track track,
  });

  Future<void> removeTrackFromPlaylist({
    required String playlistId,
    required String trackId,
  });
}
