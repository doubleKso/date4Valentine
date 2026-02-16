import 'package:get_it/get_it.dart';
import 'package:just_audio/just_audio.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:youtube_explode_dart/youtube_explode_dart.dart';

import '../../features/music/data/datasources/local_music_data_source.dart';
import '../../features/music/data/datasources/youtube_music_data_source.dart';
import '../../features/music/data/repositories/music_repository_impl.dart';
import '../../features/music/domain/repositories/music_repository.dart';
import '../../features/music/domain/usecases/get_offline_music.dart';
import '../../features/music/domain/usecases/resolve_playable_stream_url.dart';
import '../../features/music/domain/usecases/search_online_music.dart';
import '../../features/music/presentation/bloc/music_library_bloc.dart';
import '../../features/music/presentation/bloc/player_bloc.dart';

final getIt = GetIt.instance;

Future<void> configureDependencies() async {
  if (getIt.isRegistered<MusicRepository>()) {
    return;
  }

  getIt.registerLazySingleton(YoutubeExplode.new);
  getIt.registerLazySingleton(OnAudioQuery.new);
  getIt.registerLazySingleton(AudioPlayer.new);

  getIt.registerLazySingleton(
    () => YouTubeMusicDataSource(getIt<YoutubeExplode>()),
  );

  getIt.registerLazySingleton(
    () => LocalMusicDataSource(getIt<OnAudioQuery>()),
  );

  getIt.registerLazySingleton<MusicRepository>(
    () => MusicRepositoryImpl(
      onlineDataSource: getIt<YouTubeMusicDataSource>(),
      localDataSource: getIt<LocalMusicDataSource>(),
    ),
  );

  getIt.registerLazySingleton(
    () => SearchOnlineMusic(getIt<MusicRepository>()),
  );

  getIt.registerLazySingleton(
    () => GetOfflineMusic(getIt<MusicRepository>()),
  );

  getIt.registerLazySingleton(
    () => ResolvePlayableStreamUrl(getIt<MusicRepository>()),
  );

  getIt.registerFactory(
    () => MusicLibraryBloc(
      getOfflineMusic: getIt<GetOfflineMusic>(),
      searchOnlineMusic: getIt<SearchOnlineMusic>(),
    )..add(const MusicLibraryStarted()),
  );

  getIt.registerFactory(
    () => PlayerBloc(
      audioPlayer: getIt<AudioPlayer>(),
      resolvePlayableStreamUrl: getIt<ResolvePlayableStreamUrl>(),
    ),
  );
}
