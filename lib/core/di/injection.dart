import 'package:get_it/get_it.dart';
import 'package:just_audio/just_audio.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:youtube_explode_dart/youtube_explode_dart.dart';

import '../../features/music/data/datasources/collection_local_data_source.dart';
import '../../features/music/data/datasources/local_music_data_source.dart';
import '../../features/music/data/datasources/track_download_data_source.dart';
import '../../features/music/data/datasources/youtube_music_data_source.dart';
import '../../features/music/data/repositories/music_repository_impl.dart';
import '../../features/music/domain/repositories/music_repository.dart';
import '../../features/music/domain/usecases/add_track_to_playlist.dart';
import '../../features/music/domain/usecases/create_playlist.dart';
import '../../features/music/domain/usecases/download_online_track.dart';
import '../../features/music/domain/usecases/get_downloaded_music.dart';
import '../../features/music/domain/usecases/get_favorite_tracks.dart';
import '../../features/music/domain/usecases/get_offline_music.dart';
import '../../features/music/domain/usecases/get_playlists.dart';
import '../../features/music/domain/usecases/remove_track_from_playlist.dart';
import '../../features/music/domain/usecases/resolve_playable_stream_url.dart';
import '../../features/music/domain/usecases/search_online_music.dart';
import '../../features/music/domain/usecases/toggle_favorite_track.dart';
import '../../features/music/presentation/bloc/music_library_bloc.dart';
import '../../features/music/presentation/bloc/player_bloc.dart';

final getIt = GetIt.instance;

Future<void> configureDependencies() async {
  if (getIt.isRegistered<MusicRepository>()) {
    return;
  }

  final sharedPreferences = await SharedPreferences.getInstance();

  getIt.registerLazySingleton(YoutubeExplode.new);
  getIt.registerLazySingleton(OnAudioQuery.new);
  getIt.registerLazySingleton(AudioPlayer.new);
  getIt.registerSingleton<SharedPreferences>(sharedPreferences);

  getIt.registerLazySingleton(
    () => YouTubeMusicDataSource(getIt<YoutubeExplode>()),
  );

  getIt.registerLazySingleton(
    () => LocalMusicDataSource(getIt<OnAudioQuery>()),
  );

  getIt.registerLazySingleton(
    () => CollectionLocalDataSource(getIt<SharedPreferences>()),
  );

  getIt.registerLazySingleton(
    () => TrackDownloadDataSource(getIt<YouTubeMusicDataSource>()),
  );

  getIt.registerLazySingleton<MusicRepository>(
    () => MusicRepositoryImpl(
      onlineDataSource: getIt<YouTubeMusicDataSource>(),
      localDataSource: getIt<LocalMusicDataSource>(),
      collectionLocalDataSource: getIt<CollectionLocalDataSource>(),
      trackDownloadDataSource: getIt<TrackDownloadDataSource>(),
    ),
  );

  getIt.registerLazySingleton(
    () => SearchOnlineMusic(getIt<MusicRepository>()),
  );

  getIt.registerLazySingleton(() => GetOfflineMusic(getIt<MusicRepository>()));

  getIt.registerLazySingleton(
    () => ResolvePlayableStreamUrl(getIt<MusicRepository>()),
  );

  getIt.registerLazySingleton(
    () => DownloadOnlineTrack(getIt<MusicRepository>()),
  );

  getIt.registerLazySingleton(
    () => GetDownloadedMusic(getIt<MusicRepository>()),
  );

  getIt.registerLazySingleton(
    () => GetFavoriteTracks(getIt<MusicRepository>()),
  );

  getIt.registerLazySingleton(
    () => ToggleFavoriteTrack(getIt<MusicRepository>()),
  );

  getIt.registerLazySingleton(() => GetPlaylists(getIt<MusicRepository>()));

  getIt.registerLazySingleton(() => CreatePlaylist(getIt<MusicRepository>()));

  getIt.registerLazySingleton(
    () => AddTrackToPlaylist(getIt<MusicRepository>()),
  );

  getIt.registerLazySingleton(
    () => RemoveTrackFromPlaylist(getIt<MusicRepository>()),
  );

  getIt.registerFactory(
    () => MusicLibraryBloc(
      getOfflineMusic: getIt<GetOfflineMusic>(),
      searchOnlineMusic: getIt<SearchOnlineMusic>(),
      downloadOnlineTrack: getIt<DownloadOnlineTrack>(),
      getDownloadedMusic: getIt<GetDownloadedMusic>(),
      getFavoriteTracks: getIt<GetFavoriteTracks>(),
      toggleFavoriteTrack: getIt<ToggleFavoriteTrack>(),
      getPlaylists: getIt<GetPlaylists>(),
      createPlaylist: getIt<CreatePlaylist>(),
      addTrackToPlaylist: getIt<AddTrackToPlaylist>(),
      removeTrackFromPlaylist: getIt<RemoveTrackFromPlaylist>(),
    )..add(const MusicLibraryStarted()),
  );

  getIt.registerFactory(
    () => PlayerBloc(
      audioPlayer: getIt<AudioPlayer>(),
      resolvePlayableStreamUrl: getIt<ResolvePlayableStreamUrl>(),
    ),
  );
}
