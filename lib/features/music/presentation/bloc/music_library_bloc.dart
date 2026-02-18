import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/playlist.dart';
import '../../domain/entities/track.dart';
import '../../domain/usecases/add_track_to_playlist.dart';
import '../../domain/usecases/create_playlist.dart';
import '../../domain/usecases/download_online_track.dart';
import '../../domain/usecases/get_downloaded_music.dart';
import '../../domain/usecases/get_favorite_tracks.dart';
import '../../domain/usecases/get_offline_music.dart';
import '../../domain/usecases/get_playlists.dart';
import '../../domain/usecases/remove_track_from_playlist.dart';
import '../../domain/usecases/search_online_music.dart';
import '../../domain/usecases/toggle_favorite_track.dart';

part 'music_library_event.dart';
part 'music_library_state.dart';

class MusicLibraryBloc extends Bloc<MusicLibraryEvent, MusicLibraryState> {
  MusicLibraryBloc({
    required GetOfflineMusic getOfflineMusic,
    required SearchOnlineMusic searchOnlineMusic,
    required DownloadOnlineTrack downloadOnlineTrack,
    required GetDownloadedMusic getDownloadedMusic,
    required GetFavoriteTracks getFavoriteTracks,
    required ToggleFavoriteTrack toggleFavoriteTrack,
    required GetPlaylists getPlaylists,
    required CreatePlaylist createPlaylist,
    required AddTrackToPlaylist addTrackToPlaylist,
    required RemoveTrackFromPlaylist removeTrackFromPlaylist,
  }) : _getOfflineMusic = getOfflineMusic,
       _searchOnlineMusic = searchOnlineMusic,
       _downloadOnlineTrack = downloadOnlineTrack,
       _getDownloadedMusic = getDownloadedMusic,
       _getFavoriteTracks = getFavoriteTracks,
       _toggleFavoriteTrack = toggleFavoriteTrack,
       _getPlaylists = getPlaylists,
       _createPlaylist = createPlaylist,
       _addTrackToPlaylist = addTrackToPlaylist,
       _removeTrackFromPlaylist = removeTrackFromPlaylist,
       super(const MusicLibraryState()) {
    on<MusicLibraryStarted>(_onStarted);
    on<MusicLibraryOfflineRefreshRequested>(_onRefreshOffline);
    on<MusicLibraryCollectionsRefreshRequested>(_onRefreshCollections);
    on<MusicLibraryOnlineSearchRequested>(_onSearchOnline);
    on<MusicLibraryDownloadRequested>(_onDownloadRequested);
    on<MusicLibraryFavoriteToggled>(_onFavoriteToggled);
    on<MusicLibraryPlaylistCreated>(_onPlaylistCreated);
    on<MusicLibraryTrackAddedToPlaylist>(_onTrackAddedToPlaylist);
    on<MusicLibraryTrackRemovedFromPlaylist>(_onTrackRemovedFromPlaylist);
    on<MusicLibraryMessageConsumed>(_onMessageConsumed);
    on<_MusicLibraryDownloadProgressChanged>(_onDownloadProgressChanged);
  }

  final GetOfflineMusic _getOfflineMusic;
  final SearchOnlineMusic _searchOnlineMusic;
  final DownloadOnlineTrack _downloadOnlineTrack;
  final GetDownloadedMusic _getDownloadedMusic;
  final GetFavoriteTracks _getFavoriteTracks;
  final ToggleFavoriteTrack _toggleFavoriteTrack;
  final GetPlaylists _getPlaylists;
  final CreatePlaylist _createPlaylist;
  final AddTrackToPlaylist _addTrackToPlaylist;
  final RemoveTrackFromPlaylist _removeTrackFromPlaylist;

  Future<void> _onStarted(
    MusicLibraryStarted event,
    Emitter<MusicLibraryState> emit,
  ) async {
    await _loadOfflineTracks(emit);
    await _loadCollections(emit);
  }

  Future<void> _onRefreshOffline(
    MusicLibraryOfflineRefreshRequested event,
    Emitter<MusicLibraryState> emit,
  ) async {
    await _loadOfflineTracks(emit);
  }

  Future<void> _onRefreshCollections(
    MusicLibraryCollectionsRefreshRequested event,
    Emitter<MusicLibraryState> emit,
  ) async {
    await _loadCollections(emit);
  }

  Future<void> _loadOfflineTracks(Emitter<MusicLibraryState> emit) async {
    emit(
      state.copyWith(
        status: MusicLibraryStatus.loadingOffline,
        clearError: true,
        clearInfo: true,
      ),
    );

    try {
      final tracks = await _getOfflineMusic();
      emit(
        state.copyWith(
          status: MusicLibraryStatus.ready,
          offlineTracks: tracks,
          permissionDenied: false,
          clearError: true,
        ),
      );
    } catch (error) {
      final message = error.toString();
      emit(
        state.copyWith(
          status: MusicLibraryStatus.failure,
          errorMessage: message,
          permissionDenied: message.toLowerCase().contains('permission'),
        ),
      );
    }
  }

  Future<void> _loadCollections(Emitter<MusicLibraryState> emit) async {
    emit(
      state.copyWith(
        status: MusicLibraryStatus.loadingCollections,
        clearError: true,
      ),
    );

    try {
      final downloadedTracks = await _getDownloadedMusic();
      final favoriteTracks = await _getFavoriteTracks();
      final playlists = await _getPlaylists();

      emit(
        state.copyWith(
          status: MusicLibraryStatus.ready,
          downloadedTracks: downloadedTracks,
          favoriteTracks: favoriteTracks,
          playlists: playlists,
          clearError: true,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: MusicLibraryStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  Future<void> _onSearchOnline(
    MusicLibraryOnlineSearchRequested event,
    Emitter<MusicLibraryState> emit,
  ) async {
    final query = event.query.trim();

    if (query.isEmpty) {
      emit(
        state.copyWith(
          status: MusicLibraryStatus.ready,
          onlineTracks: const [],
          query: '',
          clearError: true,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        status: MusicLibraryStatus.searchingOnline,
        query: query,
        clearError: true,
      ),
    );

    try {
      final tracks = await _searchOnlineMusic(query);
      emit(
        state.copyWith(
          status: MusicLibraryStatus.ready,
          onlineTracks: tracks,
          query: query,
          clearError: true,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: MusicLibraryStatus.failure,
          errorMessage: error.toString(),
          query: query,
        ),
      );
    }
  }

  Future<void> _onDownloadRequested(
    MusicLibraryDownloadRequested event,
    Emitter<MusicLibraryState> emit,
  ) async {
    final track = event.track;

    if (track.source != TrackSource.online) {
      emit(
        state.copyWith(infoMessage: 'Only online tracks can be downloaded.'),
      );
      return;
    }

    if (state.isTrackDownloaded(track)) {
      emit(state.copyWith(infoMessage: 'Track already downloaded.'));
      return;
    }

    if (state.isDownloadingTrack(track.id)) {
      return;
    }

    final progressById = Map<String, double>.from(
      state.downloadProgressByTrackId,
    )..[track.id] = 0;

    emit(
      state.copyWith(
        downloadProgressByTrackId: progressById,
        clearError: true,
        clearInfo: true,
      ),
    );

    try {
      await _downloadOnlineTrack(
        track,
        onProgress: (progress) {
          add(
            _MusicLibraryDownloadProgressChanged(
              trackId: track.id,
              progress: progress,
            ),
          );
        },
      );

      final nextProgress = Map<String, double>.from(
        state.downloadProgressByTrackId,
      )..remove(track.id);

      final downloadedTracks = await _getDownloadedMusic();

      emit(
        state.copyWith(
          status: MusicLibraryStatus.ready,
          downloadedTracks: downloadedTracks,
          downloadProgressByTrackId: nextProgress,
          infoMessage: 'Downloaded: ${track.title}',
          clearError: true,
        ),
      );
    } catch (error) {
      final nextProgress = Map<String, double>.from(
        state.downloadProgressByTrackId,
      )..remove(track.id);

      emit(
        state.copyWith(
          status: MusicLibraryStatus.failure,
          downloadProgressByTrackId: nextProgress,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  Future<void> _onFavoriteToggled(
    MusicLibraryFavoriteToggled event,
    Emitter<MusicLibraryState> emit,
  ) async {
    try {
      await _toggleFavoriteTrack(event.track);
      final favorites = await _getFavoriteTracks();

      emit(
        state.copyWith(
          favoriteTracks: favorites,
          status: MusicLibraryStatus.ready,
          clearError: true,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: MusicLibraryStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  Future<void> _onPlaylistCreated(
    MusicLibraryPlaylistCreated event,
    Emitter<MusicLibraryState> emit,
  ) async {
    try {
      await _createPlaylist(event.name);
      final playlists = await _getPlaylists();

      emit(
        state.copyWith(
          playlists: playlists,
          status: MusicLibraryStatus.ready,
          infoMessage: 'Playlist created: ${event.name.trim()}',
          clearError: true,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: MusicLibraryStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  Future<void> _onTrackAddedToPlaylist(
    MusicLibraryTrackAddedToPlaylist event,
    Emitter<MusicLibraryState> emit,
  ) async {
    try {
      await _addTrackToPlaylist(
        playlistId: event.playlistId,
        track: event.track,
      );

      final playlists = await _getPlaylists();

      emit(
        state.copyWith(
          playlists: playlists,
          status: MusicLibraryStatus.ready,
          infoMessage: 'Track added to playlist.',
          clearError: true,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: MusicLibraryStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  Future<void> _onTrackRemovedFromPlaylist(
    MusicLibraryTrackRemovedFromPlaylist event,
    Emitter<MusicLibraryState> emit,
  ) async {
    try {
      await _removeTrackFromPlaylist(
        playlistId: event.playlistId,
        trackId: event.trackId,
      );

      final playlists = await _getPlaylists();

      emit(
        state.copyWith(
          playlists: playlists,
          status: MusicLibraryStatus.ready,
          infoMessage: 'Track removed from playlist.',
          clearError: true,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: MusicLibraryStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  void _onMessageConsumed(
    MusicLibraryMessageConsumed event,
    Emitter<MusicLibraryState> emit,
  ) {
    emit(state.copyWith(clearError: true, clearInfo: true));
  }

  void _onDownloadProgressChanged(
    _MusicLibraryDownloadProgressChanged event,
    Emitter<MusicLibraryState> emit,
  ) {
    if (!state.downloadProgressByTrackId.containsKey(event.trackId)) {
      return;
    }

    final nextProgress = Map<String, double>.from(
      state.downloadProgressByTrackId,
    )..[event.trackId] = event.progress.clamp(0, 1);

    emit(state.copyWith(downloadProgressByTrackId: nextProgress));
  }
}
