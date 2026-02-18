import 'package:on_audio_query/on_audio_query.dart';

import '../../domain/entities/track.dart';

class LocalMusicDataSource {
  LocalMusicDataSource(this._audioQuery);

  final OnAudioQuery _audioQuery;

  Future<List<Track>> getDeviceTracks() async {
    final hasPermission = await _audioQuery.checkAndRequest();
    if (!hasPermission) {
      throw Exception('Audio permission denied.');
    }

    final songs = await _audioQuery.querySongs(
      sortType: SongSortType.TITLE,
      orderType: OrderType.ASC_OR_SMALLER,
      uriType: UriType.EXTERNAL,
    );

    return songs
        .where((song) => song.isMusic ?? true)
        .map(
          (song) => Track(
            id: song.id.toString(),
            title: song.title,
            artist: song.artist ?? 'Unknown artist',
            duration: Duration(milliseconds: song.duration ?? 0),
            localPath: song.data,
            album: song.album,
            source: TrackSource.device,
          ),
        )
        .toList();
  }
}
