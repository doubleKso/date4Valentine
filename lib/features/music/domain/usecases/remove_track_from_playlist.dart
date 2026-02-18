import '../repositories/music_repository.dart';

class RemoveTrackFromPlaylist {
  const RemoveTrackFromPlaylist(this._repository);

  final MusicRepository _repository;

  Future<void> call({required String playlistId, required String trackId}) {
    return _repository.removeTrackFromPlaylist(
      playlistId: playlistId,
      trackId: trackId,
    );
  }
}
