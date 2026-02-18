import '../entities/track.dart';
import '../repositories/music_repository.dart';

class DownloadOnlineTrack {
  const DownloadOnlineTrack(this._repository);

  final MusicRepository _repository;

  Future<Track> call(
    Track track, {
    void Function(double progress)? onProgress,
  }) {
    return _repository.downloadOnlineTrackAsHiResMp3(
      track,
      onProgress: onProgress,
    );
  }
}
