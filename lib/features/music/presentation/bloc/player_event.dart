part of 'player_bloc.dart';

sealed class PlayerEvent extends Equatable {
  const PlayerEvent();

  @override
  List<Object?> get props => [];
}

class PlayerTrackRequested extends PlayerEvent {
  const PlayerTrackRequested(this.track);

  final Track track;

  @override
  List<Object?> get props => [track];
}

class PlayerTogglePlayPausePressed extends PlayerEvent {
  const PlayerTogglePlayPausePressed();
}

class PlayerSeekRequested extends PlayerEvent {
  const PlayerSeekRequested(this.position);

  final Duration position;

  @override
  List<Object?> get props => [position];
}

class _PlayerPositionChanged extends PlayerEvent {
  const _PlayerPositionChanged(this.position);

  final Duration position;

  @override
  List<Object?> get props => [position];
}

class _PlayerDurationChanged extends PlayerEvent {
  const _PlayerDurationChanged(this.duration);

  final Duration? duration;

  @override
  List<Object?> get props => [duration];
}

class _PlayerPlaybackStateChanged extends PlayerEvent {
  const _PlayerPlaybackStateChanged(this.playerState);

  final just_audio.PlayerState playerState;

  @override
  List<Object?> get props => [playerState];
}
