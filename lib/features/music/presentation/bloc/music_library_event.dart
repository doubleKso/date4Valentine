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

class MusicLibraryOnlineSearchRequested extends MusicLibraryEvent {
  const MusicLibraryOnlineSearchRequested(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}
