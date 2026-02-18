import '../entities/track.dart';
import '../repositories/music_repository.dart';

class ToggleFavoriteTrack {
  const ToggleFavoriteTrack(this._repository);

  final MusicRepository _repository;

  Future<void> call(Track track) {
    return _repository.toggleFavoriteTrack(track);
  }
}
