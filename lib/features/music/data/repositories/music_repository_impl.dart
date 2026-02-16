import '../../domain/entities/track.dart';
import '../../domain/repositories/music_repository.dart';
import '../datasources/local_music_data_source.dart';
import '../datasources/youtube_music_data_source.dart';

class MusicRepositoryImpl implements MusicRepository {
  MusicRepositoryImpl({
    required YouTubeMusicDataSource onlineDataSource,
    required LocalMusicDataSource localDataSource,
  })  : _onlineDataSource = onlineDataSource,
        _localDataSource = localDataSource;

  final YouTubeMusicDataSource _onlineDataSource;
  final LocalMusicDataSource _localDataSource;

  @override
  Future<List<Track>> getOfflineTracks() {
    return _localDataSource.getDeviceTracks();
  }

  @override
  Future<String?> resolveOnlineTrackUrl(String videoId) {
    return _onlineDataSource.resolvePlayableUrl(videoId);
  }

  @override
  Future<List<Track>> searchOnlineTracks(String query) {
    return _onlineDataSource.searchTracks(query);
  }
}
