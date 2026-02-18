part of 'music_library_bloc.dart';

sealed class MusicLibraryEvent extends Equatable {
  const MusicLibraryEvent();

  @override
  List<Object?> get props => [];
}

class MusicLibraryStarted extends MusicLibraryEvent {
  const MusicLibraryStarted();
}

class MusicLibraryOfflineRefreshRequested extends MusicLibraryEvent {
  const MusicLibraryOfflineRefreshRequested();
}

class MusicLibraryCollectionsRefreshRequested extends MusicLibraryEvent {
  const MusicLibraryCollectionsRefreshRequested();
}

class MusicLibraryOnlineSearchRequested extends MusicLibraryEvent {
  const MusicLibraryOnlineSearchRequested(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

class MusicLibraryDownloadRequested extends MusicLibraryEvent {
  const MusicLibraryDownloadRequested(this.track);

  final Track track;

  @override
  List<Object?> get props => [track];
}

class MusicLibraryFavoriteToggled extends MusicLibraryEvent {
  const MusicLibraryFavoriteToggled(this.track);

  final Track track;

  @override
  List<Object?> get props => [track];
}

class MusicLibraryPlaylistCreated extends MusicLibraryEvent {
  const MusicLibraryPlaylistCreated(this.name);

  final String name;

  @override
  List<Object?> get props => [name];
}

class MusicLibraryTrackAddedToPlaylist extends MusicLibraryEvent {
  const MusicLibraryTrackAddedToPlaylist({
    required this.playlistId,
    required this.track,
  });

  final String playlistId;
  final Track track;

  @override
  List<Object?> get props => [playlistId, track];
}

class MusicLibraryTrackRemovedFromPlaylist extends MusicLibraryEvent {
  const MusicLibraryTrackRemovedFromPlaylist({
    required this.playlistId,
    required this.trackId,
  });

  final String playlistId;
  final String trackId;

  @override
  List<Object?> get props => [playlistId, trackId];
}

class MusicLibraryMessageConsumed extends MusicLibraryEvent {
  const MusicLibraryMessageConsumed();
}

class _MusicLibraryDownloadProgressChanged extends MusicLibraryEvent {
  const _MusicLibraryDownloadProgressChanged({
    required this.trackId,
    required this.progress,
  });

  final String trackId;
  final double progress;

  @override
  List<Object?> get props => [trackId, progress];
}
