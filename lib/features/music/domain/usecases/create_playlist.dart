import '../repositories/music_repository.dart';

class CreatePlaylist {
  const CreatePlaylist(this._repository);

  final MusicRepository _repository;

  Future<void> call(String name) {
    return _repository.createPlaylist(name);
  }
}
