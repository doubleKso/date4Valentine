import '../repositories/music_repository.dart';

class ResolvePlayableStreamUrl {
  const ResolvePlayableStreamUrl(this._repository);

  final MusicRepository _repository;

  Future<String?> call(String videoId) {
    return _repository.resolveOnlineTrackUrl(videoId);
  }
}
