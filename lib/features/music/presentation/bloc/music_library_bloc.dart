import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/track.dart';
import '../../domain/usecases/get_offline_music.dart';
import '../../domain/usecases/search_online_music.dart';

part 'music_library_event.dart';
part 'music_library_state.dart';

class MusicLibraryBloc extends Bloc<MusicLibraryEvent, MusicLibraryState> {
  MusicLibraryBloc({
    required GetOfflineMusic getOfflineMusic,
    required SearchOnlineMusic searchOnlineMusic,
  })  : _getOfflineMusic = getOfflineMusic,
        _searchOnlineMusic = searchOnlineMusic,
        super(const MusicLibraryState()) {
    on<MusicLibraryStarted>(_onStarted);
    on<MusicLibraryOfflineRefreshRequested>(_onRefreshOffline);
    on<MusicLibraryOnlineSearchRequested>(_onSearchOnline);
  }

  final GetOfflineMusic _getOfflineMusic;
  final SearchOnlineMusic _searchOnlineMusic;

  Future<void> _onStarted(
    MusicLibraryStarted event,
    Emitter<MusicLibraryState> emit,
  ) async {
    await _loadOfflineTracks(emit);
  }

  Future<void> _onRefreshOffline(
    MusicLibraryOfflineRefreshRequested event,
    Emitter<MusicLibraryState> emit,
  ) async {
    await _loadOfflineTracks(emit);
  }

  Future<void> _loadOfflineTracks(Emitter<MusicLibraryState> emit) async {
    emit(
      state.copyWith(
        status: MusicLibraryStatus.loadingOffline,
        clearError: true,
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
}
