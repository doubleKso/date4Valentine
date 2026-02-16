import '../entities/track.dart';

abstract class MusicRepository {
  Future<List<Track>> searchOnlineTracks(String query);

  Future<List<Track>> getOfflineTracks();

  Future<String?> resolveOnlineTrackUrl(String videoId);
}
