import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:just_audio/just_audio.dart' as just_audio;

import '../../domain/entities/track.dart';
import '../../domain/usecases/resolve_playable_stream_url.dart';

part 'player_event.dart';
part 'player_state.dart';

class PlayerBloc extends Bloc<PlayerEvent, PlayerBlocState> {
  PlayerBloc({
    required just_audio.AudioPlayer audioPlayer,
    required ResolvePlayableStreamUrl resolvePlayableStreamUrl,
  }) : _audioPlayer = audioPlayer,
       _resolvePlayableStreamUrl = resolvePlayableStreamUrl,
       super(const PlayerBlocState()) {
    on<PlayerTrackRequested>(_onTrackRequested);
    on<PlayerTogglePlayPausePressed>(_onTogglePlayPause);
    on<PlayerSeekRequested>(_onSeekRequested);
    on<_PlayerPositionChanged>(_onPositionChanged);
    on<_PlayerDurationChanged>(_onDurationChanged);
    on<_PlayerPlaybackStateChanged>(_onPlaybackStateChanged);

    _positionSub = _audioPlayer.positionStream.listen(
      (position) => add(_PlayerPositionChanged(position)),
    );

    _durationSub = _audioPlayer.durationStream.listen(
      (duration) => add(_PlayerDurationChanged(duration)),
    );

    _playbackStateSub = _audioPlayer.playerStateStream.listen(
      (playerState) => add(_PlayerPlaybackStateChanged(playerState)),
    );
  }

  final just_audio.AudioPlayer _audioPlayer;
  final ResolvePlayableStreamUrl _resolvePlayableStreamUrl;

  late final StreamSubscription<Duration> _positionSub;
  late final StreamSubscription<Duration?> _durationSub;
  late final StreamSubscription<just_audio.PlayerState> _playbackStateSub;

  Future<void> _onTrackRequested(
    PlayerTrackRequested event,
    Emitter<PlayerBlocState> emit,
  ) async {
    emit(
      state.copyWith(
        currentTrack: event.track,
        isBuffering: true,
        isPlaying: false,
        position: Duration.zero,
        clearError: true,
      ),
    );

    try {
      final playableTrack = await _resolveTrackForPlayback(event.track);
      final sourceUri = _toUri(playableTrack);

      if (sourceUri == null) {
        throw Exception('Unable to play this track. Source is missing.');
      }

      await _audioPlayer.setAudioSource(
        just_audio.AudioSource.uri(
          sourceUri,
          tag: MediaItem(
            id: playableTrack.id,
            title: playableTrack.title,
            artist: playableTrack.artist,
            album: playableTrack.album ?? 'JAMJAR',
            artUri: Uri.tryParse(playableTrack.thumbnailUrl ?? ''),
          ),
        ),
      );

      await _audioPlayer.play();

      emit(
        state.copyWith(
          currentTrack: playableTrack,
          isBuffering: false,
          isPlaying: true,
          duration: _audioPlayer.duration ?? Duration.zero,
          clearError: true,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          isBuffering: false,
          isPlaying: false,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  Future<Track> _resolveTrackForPlayback(Track track) async {
    if (track.source != TrackSource.online) {
      return track;
    }

    if (track.streamUrl?.isNotEmpty == true) {
      return track;
    }

    final streamUrl = await _resolvePlayableStreamUrl(track.id);
    if (streamUrl == null || streamUrl.isEmpty) {
      throw Exception('No playable audio stream found for this track.');
    }

    return track.copyWith(streamUrl: streamUrl);
  }

  Uri? _toUri(Track track) {
    if (track.source != TrackSource.online) {
      final localPath = track.localPath;
      if (localPath == null || localPath.isEmpty) {
        return null;
      }
      return Uri.file(localPath);
    }

    final streamUrl = track.streamUrl;
    if (streamUrl == null || streamUrl.isEmpty) {
      return null;
    }

    return Uri.tryParse(streamUrl);
  }

  Future<void> _onTogglePlayPause(
    PlayerTogglePlayPausePressed event,
    Emitter<PlayerBlocState> emit,
  ) async {
    if (state.currentTrack == null) {
      return;
    }

    if (_audioPlayer.playing) {
      await _audioPlayer.pause();
    } else {
      await _audioPlayer.play();
    }
  }

  Future<void> _onSeekRequested(
    PlayerSeekRequested event,
    Emitter<PlayerBlocState> emit,
  ) async {
    await _audioPlayer.seek(event.position);
  }

  void _onPositionChanged(
    _PlayerPositionChanged event,
    Emitter<PlayerBlocState> emit,
  ) {
    emit(state.copyWith(position: event.position));
  }

  void _onDurationChanged(
    _PlayerDurationChanged event,
    Emitter<PlayerBlocState> emit,
  ) {
    emit(state.copyWith(duration: event.duration ?? Duration.zero));
  }

  void _onPlaybackStateChanged(
    _PlayerPlaybackStateChanged event,
    Emitter<PlayerBlocState> emit,
  ) {
    final processingState = event.playerState.processingState;

    emit(
      state.copyWith(
        isPlaying: event.playerState.playing,
        isBuffering:
            processingState == just_audio.ProcessingState.loading ||
            processingState == just_audio.ProcessingState.buffering,
      ),
    );

    if (processingState == just_audio.ProcessingState.completed) {
      _audioPlayer.seek(Duration.zero);
      _audioPlayer.pause();
    }
  }

  @override
  Future<void> close() async {
    await _positionSub.cancel();
    await _durationSub.cancel();
    await _playbackStateSub.cancel();
    return super.close();
  }
}
