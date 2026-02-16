part of 'player_bloc.dart';

class PlayerBlocState extends Equatable {
  const PlayerBlocState({
    this.currentTrack,
    this.isPlaying = false,
    this.isBuffering = false,
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.errorMessage,
  });

  final Track? currentTrack;
  final bool isPlaying;
  final bool isBuffering;
  final Duration position;
  final Duration duration;
  final String? errorMessage;

  PlayerBlocState copyWith({
    Track? currentTrack,
    bool keepCurrentTrack = true,
    bool? isPlaying,
    bool? isBuffering,
    Duration? position,
    Duration? duration,
    String? errorMessage,
    bool clearError = false,
  }) {
    return PlayerBlocState(
      currentTrack: keepCurrentTrack ? currentTrack ?? this.currentTrack : null,
      isPlaying: isPlaying ?? this.isPlaying,
      isBuffering: isBuffering ?? this.isBuffering,
      position: position ?? this.position,
      duration: duration ?? this.duration,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        currentTrack,
        isPlaying,
        isBuffering,
        position,
        duration,
        errorMessage,
      ];
}
