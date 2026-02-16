part of 'music_library_bloc.dart';

enum MusicLibraryStatus {
  initial,
  loadingOffline,
  searchingOnline,
  ready,
  failure,
}

class MusicLibraryState extends Equatable {
  const MusicLibraryState({
    this.status = MusicLibraryStatus.initial,
    this.offlineTracks = const [],
    this.onlineTracks = const [],
    this.query = '',
    this.errorMessage,
    this.permissionDenied = false,
  });

  final MusicLibraryStatus status;
  final List<Track> offlineTracks;
  final List<Track> onlineTracks;
  final String query;
  final String? errorMessage;
  final bool permissionDenied;

  bool get isSearching => status == MusicLibraryStatus.searchingOnline;

  bool get isLoadingOffline => status == MusicLibraryStatus.loadingOffline;

  MusicLibraryState copyWith({
    MusicLibraryStatus? status,
    List<Track>? offlineTracks,
    List<Track>? onlineTracks,
    String? query,
    String? errorMessage,
    bool clearError = false,
    bool? permissionDenied,
  }) {
    return MusicLibraryState(
      status: status ?? this.status,
      offlineTracks: offlineTracks ?? this.offlineTracks,
      onlineTracks: onlineTracks ?? this.onlineTracks,
      query: query ?? this.query,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      permissionDenied: permissionDenied ?? this.permissionDenied,
    );
  }

  @override
  List<Object?> get props => [
        status,
        offlineTracks,
        onlineTracks,
        query,
        errorMessage,
        permissionDenied,
      ];
}
