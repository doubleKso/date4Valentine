import '../entities/track.dart';
import '../repositories/music_repository.dart';

class SearchOnlineMusic {
  const SearchOnlineMusic(this._repository);

  final MusicRepository _repository;

  Future<List<Track>> call(String query) {
    return _repository.searchOnlineTracks(query);
  }
}
