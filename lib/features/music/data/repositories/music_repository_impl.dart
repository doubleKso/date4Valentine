import '../../domain/entities/playlist.dart';
import '../../domain/entities/track.dart';
import '../../domain/repositories/music_repository.dart';
import '../datasources/collection_local_data_source.dart';
import '../datasources/local_music_data_source.dart';
import '../datasources/track_download_data_source.dart';
import '../datasources/youtube_music_data_source.dart';

class MusicRepositoryImpl implements MusicRepository {
  MusicRepositoryImpl({
    required YouTubeMusicDataSource onlineDataSource,
    required LocalMusicDataSource localDataSource,
    required CollectionLocalDataSource collectionLocalDataSource,
    required TrackDownloadDataSource trackDownloadDataSource,
  }) : _onlineDataSource = onlineDataSource,
       _localDataSource = localDataSource,
       _collectionLocalDataSource = collectionLocalDataSource,
       _trackDownloadDataSource = trackDownloadDataSource;

  final YouTubeMusicDataSource _onlineDataSource;
  final LocalMusicDataSource _localDataSource;
  final CollectionLocalDataSource _collectionLocalDataSource;
  final TrackDownloadDataSource _trackDownloadDataSource;

  @override
  Future<void> addTrackToPlaylist({
    required String playlistId,
    required Track track,
  }) {
    return _collectionLocalDataSource.addTrackToPlaylist(
      playlistId: playlistId,
      track: track,
    );
  }

  @override
  Future<void> createPlaylist(String name) {
    return _collectionLocalDataSource.createPlaylist(name);
  }

  @override
  Future<Track> downloadOnlineTrackAsHiResMp3(
    Track track, {
    void Function(double progress)? onProgress,
  }) async {
    final downloadedTrack = await _trackDownloadDataSource
        .downloadTrackAsHiResMp3(track, onProgress: onProgress);

    await _collectionLocalDataSource.saveDownloadedTrack(downloadedTrack);
    return downloadedTrack;
  }

  @override
  Future<List<Track>> getDownloadedTracks() {
    return _collectionLocalDataSource.getDownloadedTracks();
  }

  @override
  Future<List<Track>> getFavoriteTracks() {
    return _collectionLocalDataSource.getFavoriteTracks();
  }

  @override
  Future<List<Track>> getOfflineTracks() {
    return _localDataSource.getDeviceTracks();
  }

  @override
  Future<List<Playlist>> getPlaylists() {
    return _collectionLocalDataSource.getPlaylists();
  }

  @override
  Future<void> removeTrackFromPlaylist({
    required String playlistId,
    required String trackId,
  }) {
    return _collectionLocalDataSource.removeTrackFromPlaylist(
      playlistId: playlistId,
      trackId: trackId,
    );
  }

  @override
  Future<String?> resolveOnlineTrackUrl(String videoId) {
    return _onlineDataSource.resolvePlayableUrl(videoId);
  }

  @override
  Future<List<Track>> searchOnlineTracks(String query) {
    return _onlineDataSource.searchTracks(query);
  }

  @override
  Future<void> toggleFavoriteTrack(Track track) {
    return _collectionLocalDataSource.toggleFavoriteTrack(track);
  }
}
