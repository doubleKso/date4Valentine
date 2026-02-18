part of 'music_library_bloc.dart';

enum MusicLibraryStatus {
  initial,
  loadingOffline,
  searchingOnline,
  loadingCollections,
  ready,
  failure,
}

class MusicLibraryState extends Equatable {
  const MusicLibraryState({
    this.status = MusicLibraryStatus.initial,
    this.offlineTracks = const [],
    this.onlineTracks = const [],
    this.downloadedTracks = const [],
    this.favoriteTracks = const [],
    this.playlists = const [],
    this.downloadProgressByTrackId = const {},
    this.query = '',
    this.errorMessage,
    this.infoMessage,
    this.permissionDenied = false,
  });

  final MusicLibraryStatus status;
  final List<Track> offlineTracks;
  final List<Track> onlineTracks;
  final List<Track> downloadedTracks;
  final List<Track> favoriteTracks;
  final List<Playlist> playlists;
  final Map<String, double> downloadProgressByTrackId;
  final String query;
  final String? errorMessage;
  final String? infoMessage;
  final bool permissionDenied;

  bool get isSearching => status == MusicLibraryStatus.searchingOnline;

  bool get isLoadingOffline => status == MusicLibraryStatus.loadingOffline;

  bool get isLoadingCollections =>
      status == MusicLibraryStatus.loadingCollections;

  bool isDownloadingTrack(String trackId) =>
      downloadProgressByTrackId.containsKey(trackId);

  double downloadProgressFor(String trackId) =>
      downloadProgressByTrackId[trackId] ?? 0;

  bool isTrackFavorite(Track track) =>
      favoriteTracks.any((favoriteTrack) => favoriteTrack.id == track.id);

  bool isTrackDownloaded(Track track) =>
      downloadedTracks.any((downloadedTrack) => downloadedTrack.id == track.id);

  MusicLibraryState copyWith({
    MusicLibraryStatus? status,
    List<Track>? offlineTracks,
    List<Track>? onlineTracks,
    List<Track>? downloadedTracks,
    List<Track>? favoriteTracks,
    List<Playlist>? playlists,
    Map<String, double>? downloadProgressByTrackId,
    String? query,
    String? errorMessage,
    String? infoMessage,
    bool clearError = false,
    bool clearInfo = false,
    bool? permissionDenied,
  }) {
    return MusicLibraryState(
      status: status ?? this.status,
      offlineTracks: offlineTracks ?? this.offlineTracks,
      onlineTracks: onlineTracks ?? this.onlineTracks,
      downloadedTracks: downloadedTracks ?? this.downloadedTracks,
      favoriteTracks: favoriteTracks ?? this.favoriteTracks,
      playlists: playlists ?? this.playlists,
      downloadProgressByTrackId:
          downloadProgressByTrackId ?? this.downloadProgressByTrackId,
      query: query ?? this.query,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      infoMessage: clearInfo ? null : infoMessage ?? this.infoMessage,
      permissionDenied: permissionDenied ?? this.permissionDenied,
    );
  }

  @override
  List<Object?> get props => [
    status,
    offlineTracks,
    onlineTracks,
    downloadedTracks,
    favoriteTracks,
    playlists,
    downloadProgressByTrackId,
    query,
    errorMessage,
    infoMessage,
    permissionDenied,
  ];
}
