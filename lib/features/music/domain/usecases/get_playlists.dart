import '../entities/playlist.dart';
import '../repositories/music_repository.dart';

class GetPlaylists {
  const GetPlaylists(this._repository);

  final MusicRepository _repository;

  Future<List<Playlist>> call() {
    return _repository.getPlaylists();
  }
}
