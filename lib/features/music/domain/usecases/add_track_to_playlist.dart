import '../entities/track.dart';
import '../repositories/music_repository.dart';

class AddTrackToPlaylist {
  const AddTrackToPlaylist(this._repository);

  final MusicRepository _repository;

  Future<void> call({required String playlistId, required Track track}) {
    return _repository.addTrackToPlaylist(playlistId: playlistId, track: track);
  }
}
