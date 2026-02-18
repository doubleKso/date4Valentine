import '../entities/track.dart';
import '../repositories/music_repository.dart';

class GetFavoriteTracks {
  const GetFavoriteTracks(this._repository);

  final MusicRepository _repository;

  Future<List<Track>> call() {
    return _repository.getFavoriteTracks();
  }
}
