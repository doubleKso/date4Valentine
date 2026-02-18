import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/playlist.dart';
import '../../domain/entities/track.dart';
import '../bloc/music_library_bloc.dart';
import '../bloc/player_bloc.dart';
import '../widgets/mini_player_card.dart';
import '../widgets/track_tile.dart';

class MusicHomePage extends StatefulWidget {
  const MusicHomePage({super.key});

  @override
  State<MusicHomePage> createState() => _MusicHomePageState();
}

class _MusicHomePageState extends State<MusicHomePage> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: BlocListener<MusicLibraryBloc, MusicLibraryState>(
        listenWhen: (previous, current) =>
            previous.errorMessage != current.errorMessage ||
            previous.infoMessage != current.infoMessage,
        listener: (context, state) {
          final message = state.errorMessage ?? state.infoMessage;
          if (message == null || message.isEmpty) {
            return;
          }

          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(message)));
          context.read<MusicLibraryBloc>().add(
            const MusicLibraryMessageConsumed(),
          );
        },
        child: Scaffold(
          body: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFFFFF7F4),
                  Color(0xFFFFEEF6),
                  Color(0xFFFFF9E7),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: SafeArea(
              child: Column(
                children: [
                  _Header(
                    searchController: _searchController,
                    onCreatePlaylistTap: () =>
                        _showCreatePlaylistDialog(context),
                  ),
                  const SizedBox(height: 12),
                  const _TopTabBar(),
                  const SizedBox(height: 8),
                  Expanded(
                    child: BlocBuilder<MusicLibraryBloc, MusicLibraryState>(
                      builder: (context, state) {
                        return TabBarView(
                          children: [
                            _OnlineTab(
                              state: state,
                              onAddToPlaylistTap: (track) {
                                _showAddToPlaylistSheet(
                                  context: context,
                                  track: track,
                                  playlists: state.playlists,
                                );
                              },
                            ),
                            _OfflineTab(
                              state: state,
                              onAddToPlaylistTap: (track) {
                                _showAddToPlaylistSheet(
                                  context: context,
                                  track: track,
                                  playlists: state.playlists,
                                );
                              },
                            ),
                            _LibraryTab(
                              state: state,
                              onAddToPlaylistTap: (track) {
                                _showAddToPlaylistSheet(
                                  context: context,
                                  track: track,
                                  playlists: state.playlists,
                                );
                              },
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          bottomNavigationBar: const MiniPlayerCard(),
        ),
      ),
    );
  }

  Future<void> _showCreatePlaylistDialog(BuildContext context) async {
    final controller = TextEditingController();
    final shouldCreate =
        await showDialog<bool>(
          context: context,
          builder: (dialogContext) {
            return AlertDialog(
              title: const Text('Create Playlist'),
              content: TextField(
                controller: controller,
                autofocus: true,
                decoration: const InputDecoration(hintText: 'Playlist name'),
                textInputAction: TextInputAction.done,
                onSubmitted: (_) {
                  Navigator.of(dialogContext).pop(true);
                },
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () {
                    Navigator.of(dialogContext).pop(true);
                  },
                  child: const Text('Create'),
                ),
              ],
            );
          },
        ) ??
        false;

    final name = controller.text.trim();
    if (!context.mounted || !shouldCreate || name.isEmpty) {
      return;
    }

    context.read<MusicLibraryBloc>().add(MusicLibraryPlaylistCreated(name));
  }

  Future<void> _showAddToPlaylistSheet({
    required BuildContext context,
    required Track track,
    required List<Playlist> playlists,
  }) async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        if (playlists.isEmpty) {
          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'No playlists yet',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                const Text('Create one first, then add tracks from search.'),
                const SizedBox(height: 14),
                FilledButton.tonal(
                  onPressed: () {
                    Navigator.pop(sheetContext);
                    _showCreatePlaylistDialog(context);
                  },
                  child: const Text('Create Playlist'),
                ),
              ],
            ),
          );
        }

        return ListView(
          shrinkWrap: true,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 8, 20, 6),
              child: Text(
                'Add to playlist',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
            ),
            for (final playlist in playlists)
              ListTile(
                leading: const Icon(Icons.queue_music_rounded),
                title: Text(playlist.name),
                subtitle: Text('${playlist.tracks.length} tracks'),
                onTap: () {
                  context.read<MusicLibraryBloc>().add(
                    MusicLibraryTrackAddedToPlaylist(
                      playlistId: playlist.id,
                      track: track,
                    ),
                  );
                  Navigator.pop(sheetContext);
                },
              ),
          ],
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.searchController,
    required this.onCreatePlaylistTap,
  });

  final TextEditingController searchController;
  final VoidCallback onCreatePlaylistTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'JAMJAR',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              FilledButton.tonalIcon(
                onPressed: onCreatePlaylistTap,
                icon: const Icon(Icons.playlist_add_circle_rounded),
                label: const Text('Playlist'),
              ),
            ],
          ),
          Text(
            'High quality downloads + favorites + playlists + background controls',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: searchController,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (value) {
                    context.read<MusicLibraryBloc>().add(
                      MusicLibraryOnlineSearchRequested(value),
                    );
                  },
                  decoration: InputDecoration(
                    hintText: 'Search YouTube tracks to stream/download',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: IconButton(
                      onPressed: () {
                        searchController.clear();
                        context.read<MusicLibraryBloc>().add(
                          const MusicLibraryOnlineSearchRequested(''),
                        );
                      },
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              FilledButton.tonal(
                onPressed: () {
                  context.read<MusicLibraryBloc>().add(
                    MusicLibraryOnlineSearchRequested(searchController.text),
                  );
                },
                child: const Text('Go'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TopTabBar extends StatelessWidget {
  const _TopTabBar();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(999),
      ),
      child: TabBar(
        dividerColor: Colors.transparent,
        indicatorSize: TabBarIndicatorSize.tab,
        indicator: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          color: colorScheme.primary,
        ),
        labelColor: Colors.white,
        unselectedLabelColor: colorScheme.primary,
        tabs: const [
          Tab(text: 'Online'),
          Tab(text: 'Offline'),
          Tab(text: 'Library'),
        ],
      ),
    );
  }
}

class _OnlineTab extends StatelessWidget {
  const _OnlineTab({required this.state, required this.onAddToPlaylistTap});

  final MusicLibraryState state;
  final ValueChanged<Track> onAddToPlaylistTap;

  @override
  Widget build(BuildContext context) {
    if (state.isSearching) {
      return const Center(child: CircularProgressIndicator());
    }

    final tracks = state.onlineTracks;
    if (tracks.isEmpty) {
      return const _EmptyState(
        icon: Icons.travel_explore_rounded,
        title: 'Search for music',
        subtitle: 'Find tracks online, stream them, or download for offline.',
      );
    }

    return _TrackList(
      tracks: tracks,
      state: state,
      onAddToPlaylistTap: onAddToPlaylistTap,
    );
  }
}

class _OfflineTab extends StatelessWidget {
  const _OfflineTab({required this.state, required this.onAddToPlaylistTap});

  final MusicLibraryState state;
  final ValueChanged<Track> onAddToPlaylistTap;

  @override
  Widget build(BuildContext context) {
    if (state.isLoadingOffline || state.isLoadingCollections) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.permissionDenied &&
        state.offlineTracks.isEmpty &&
        state.downloadedTracks.isEmpty) {
      return _PermissionState(
        onRetry: () {
          context.read<MusicLibraryBloc>().add(
            const MusicLibraryOfflineRefreshRequested(),
          );
        },
      );
    }

    if (state.downloadedTracks.isEmpty && state.offlineTracks.isEmpty) {
      return _EmptyState(
        icon: Icons.download_for_offline_outlined,
        title: 'No offline music found',
        subtitle: 'Download from online search or add songs on your device.',
        action: FilledButton.tonal(
          onPressed: () {
            context.read<MusicLibraryBloc>().add(
              const MusicLibraryCollectionsRefreshRequested(),
            );
            context.read<MusicLibraryBloc>().add(
              const MusicLibraryOfflineRefreshRequested(),
            );
          },
          child: const Text('Refresh'),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        context.read<MusicLibraryBloc>().add(
          const MusicLibraryCollectionsRefreshRequested(),
        );
        context.read<MusicLibraryBloc>().add(
          const MusicLibraryOfflineRefreshRequested(),
        );
      },
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        children: [
          if (state.downloadedTracks.isNotEmpty) ...[
            Text(
              'Downloaded in App (${state.downloadedTracks.length})',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            ...state.downloadedTracks.map(
              (track) => TrackTile(
                track: track,
                isFavorite: state.isTrackFavorite(track),
                isDownloaded: true,
                onTap: () {
                  context.read<PlayerBloc>().add(PlayerTrackRequested(track));
                },
                onFavoriteTap: () {
                  context.read<MusicLibraryBloc>().add(
                    MusicLibraryFavoriteToggled(track),
                  );
                },
                onAddToPlaylistTap: () => onAddToPlaylistTap(track),
              ),
            ),
            const SizedBox(height: 8),
          ],
          if (state.offlineTracks.isNotEmpty) ...[
            Text(
              'Device Library (${state.offlineTracks.length})',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            ...state.offlineTracks.map(
              (track) => TrackTile(
                track: track,
                isFavorite: state.isTrackFavorite(track),
                isDownloaded: false,
                onTap: () {
                  context.read<PlayerBloc>().add(PlayerTrackRequested(track));
                },
                onFavoriteTap: () {
                  context.read<MusicLibraryBloc>().add(
                    MusicLibraryFavoriteToggled(track),
                  );
                },
                onAddToPlaylistTap: () => onAddToPlaylistTap(track),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _LibraryTab extends StatelessWidget {
  const _LibraryTab({required this.state, required this.onAddToPlaylistTap});

  final MusicLibraryState state;
  final ValueChanged<Track> onAddToPlaylistTap;

  @override
  Widget build(BuildContext context) {
    if (state.favoriteTracks.isEmpty && state.playlists.isEmpty) {
      return const _EmptyState(
        icon: Icons.library_music_rounded,
        title: 'Your library is empty',
        subtitle:
            'Favorite tracks and create playlists to build your collection.',
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      children: [
        Text(
          'Favorites (${state.favoriteTracks.length})',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        if (state.favoriteTracks.isEmpty)
          const _InlineHint(text: 'No favorite tracks yet.')
        else
          ...state.favoriteTracks.map(
            (track) => TrackTile(
              track: track,
              isFavorite: true,
              isDownloaded: state.isTrackDownloaded(track),
              downloadProgress: state.isDownloadingTrack(track.id)
                  ? state.downloadProgressFor(track.id)
                  : null,
              onTap: () {
                context.read<PlayerBloc>().add(PlayerTrackRequested(track));
              },
              onFavoriteTap: () {
                context.read<MusicLibraryBloc>().add(
                  MusicLibraryFavoriteToggled(track),
                );
              },
              onAddToPlaylistTap: () => onAddToPlaylistTap(track),
              onDownloadTap: track.source == TrackSource.online
                  ? () {
                      context.read<MusicLibraryBloc>().add(
                        MusicLibraryDownloadRequested(track),
                      );
                    }
                  : null,
            ),
          ),
        const SizedBox(height: 12),
        Text(
          'Playlists (${state.playlists.length})',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        if (state.playlists.isEmpty)
          const _InlineHint(text: 'No playlists created yet.')
        else
          ...state.playlists.map(
            (playlist) => Card(
              child: ExpansionTile(
                title: Text(playlist.name),
                subtitle: Text('${playlist.tracks.length} tracks'),
                children: [
                  if (playlist.tracks.isEmpty)
                    const Padding(
                      padding: EdgeInsets.fromLTRB(16, 0, 16, 12),
                      child: _InlineHint(text: 'No tracks in this playlist.'),
                    ),
                  for (final track in playlist.tracks)
                    ListTile(
                      leading: const Icon(Icons.music_note_rounded),
                      title: Text(
                        track.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        track.artist,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: IconButton(
                        tooltip: 'Remove from playlist',
                        onPressed: () {
                          context.read<MusicLibraryBloc>().add(
                            MusicLibraryTrackRemovedFromPlaylist(
                              playlistId: playlist.id,
                              trackId: track.id,
                            ),
                          );
                        },
                        icon: const Icon(Icons.delete_outline_rounded),
                      ),
                      onTap: () {
                        context.read<PlayerBloc>().add(
                          PlayerTrackRequested(track),
                        );
                      },
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _TrackList extends StatelessWidget {
  const _TrackList({
    required this.tracks,
    required this.state,
    required this.onAddToPlaylistTap,
  });

  final List<Track> tracks;
  final MusicLibraryState state;
  final ValueChanged<Track> onAddToPlaylistTap;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      itemCount: tracks.length,
      itemBuilder: (context, index) {
        final track = tracks[index];

        return TrackTile(
          track: track,
          isFavorite: state.isTrackFavorite(track),
          isDownloaded: state.isTrackDownloaded(track),
          downloadProgress: state.isDownloadingTrack(track.id)
              ? state.downloadProgressFor(track.id)
              : null,
          onTap: () {
            context.read<PlayerBloc>().add(PlayerTrackRequested(track));
          },
          onFavoriteTap: () {
            context.read<MusicLibraryBloc>().add(
              MusicLibraryFavoriteToggled(track),
            );
          },
          onAddToPlaylistTap: () => onAddToPlaylistTap(track),
          onDownloadTap: track.source == TrackSource.online
              ? () {
                  context.read<MusicLibraryBloc>().add(
                    MusicLibraryDownloadRequested(track),
                  );
                }
              : null,
        );
      },
    );
  }
}

class _PermissionState extends StatelessWidget {
  const _PermissionState({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return _EmptyState(
      icon: Icons.lock_open_rounded,
      title: 'Audio permission is required',
      subtitle:
          'Allow media access to load your downloaded songs, then try again.',
      action: FilledButton.tonal(
        onPressed: onRetry,
        child: const Text('Retry Permission'),
      ),
    );
  }
}

class _InlineHint extends StatelessWidget {
  const _InlineHint({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(text, style: Theme.of(context).textTheme.bodyMedium);
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.action,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 56),
            const SizedBox(height: 10),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            if (action != null) ...[const SizedBox(height: 14), action!],
          ],
        ),
      ),
    );
  }
}
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';

// import '../../domain/entities/track.dart';
// import '../bloc/music_library_bloc.dart';
// import '../bloc/player_bloc.dart';
// import '../widgets/mini_player_card.dart';
// import '../widgets/track_tile.dart';

// class MusicHomePage extends StatefulWidget {
//   const MusicHomePage({super.key});

//   @override
//   State<MusicHomePage> createState() => _MusicHomePageState();
// }

// class _MusicHomePageState extends State<MusicHomePage> {
//   late final TextEditingController _searchController;

//   @override
//   void initState() {
//     super.initState();
//     _searchController = TextEditingController();
//   }

//   @override
//   void dispose() {
//     _searchController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return DefaultTabController(
//       length: 2,
//       child: Scaffold(
//         body: Container(
//           decoration: const BoxDecoration(
//             gradient: LinearGradient(
//               colors: [Color(0xFFFFF7F4), Color(0xFFFFEEF6), Color(0xFFFFF9E7)],
//               begin: Alignment.topCenter,
//               end: Alignment.bottomCenter,
//             ),
//           ),
//           child: SafeArea(
//             child: Column(
//               children: [
//                 _Header(searchController: _searchController),
//                 const SizedBox(height: 12),
//                 const _TopTabBar(),
//                 const SizedBox(height: 8),
//                 Expanded(
//                   child: BlocBuilder<MusicLibraryBloc, MusicLibraryState>(
//                     builder: (context, state) {
//                       return TabBarView(
//                         children: [
//                           _OnlineTab(state: state),
//                           _OfflineTab(state: state),
//                         ],
//                       );
//                     },
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//         bottomNavigationBar: const MiniPlayerCard(),
//       ),
//     );
//   }
// }

// class _Header extends StatelessWidget {
//   const _Header({required this.searchController});

//   final TextEditingController searchController;

//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             'JAMJAR',
//             style: Theme.of(
//               context,
//             ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900),
//           ),
//           Text(
//             'Online from YouTube + Offline downloads',
//             style: Theme.of(context).textTheme.bodyMedium,
//           ),
//           const SizedBox(height: 14),
//           Row(
//             children: [
//               Expanded(
//                 child: TextField(
//                   controller: searchController,
//                   textInputAction: TextInputAction.search,
//                   onSubmitted: (value) {
//                     context.read<MusicLibraryBloc>().add(
//                       MusicLibraryOnlineSearchRequested(value),
//                     );
//                   },
//                   decoration: InputDecoration(
//                     hintText: 'Search YouTube Music style tracks',
//                     prefixIcon: const Icon(Icons.search_rounded),
//                     suffixIcon: IconButton(
//                       onPressed: () {
//                         searchController.clear();
//                         context.read<MusicLibraryBloc>().add(
//                           const MusicLibraryOnlineSearchRequested(''),
//                         );
//                       },
//                       icon: const Icon(Icons.close_rounded),
//                     ),
//                   ),
//                 ),
//               ),
//               const SizedBox(width: 10),
//               FilledButton.tonal(
//                 onPressed: () {
//                   context.read<MusicLibraryBloc>().add(
//                     MusicLibraryOnlineSearchRequested(searchController.text),
//                   );
//                 },
//                 child: const Text('Go'),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }
// }

// class _TopTabBar extends StatelessWidget {
//   const _TopTabBar();

//   @override
//   Widget build(BuildContext context) {
//     final colorScheme = Theme.of(context).colorScheme;

//     return Container(
//       margin: const EdgeInsets.symmetric(horizontal: 16),
//       padding: const EdgeInsets.all(4),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(999),
//       ),
//       child: TabBar(
//         dividerColor: Colors.transparent,
//         indicatorSize: TabBarIndicatorSize.tab,
//         indicator: BoxDecoration(
//           borderRadius: BorderRadius.circular(999),
//           color: colorScheme.primary,
//         ),
//         labelColor: Colors.white,
//         unselectedLabelColor: colorScheme.primary,
//         tabs: const [
//           Tab(text: 'Online'),
//           Tab(text: 'Downloaded'),
//         ],
//       ),
//     );
//   }
// }

// class _OnlineTab extends StatelessWidget {
//   const _OnlineTab({required this.state});

//   final MusicLibraryState state;

//   @override
//   Widget build(BuildContext context) {
//     if (state.isSearching) {
//       return const Center(child: CircularProgressIndicator());
//     }

//     final tracks = state.onlineTracks;
//     if (tracks.isEmpty) {
//       return const _EmptyState(
//         icon: Icons.travel_explore_rounded,
//         title: 'Search for a song online',
//         subtitle: 'Type keywords above and tap Go.',
//       );
//     }

//     return _TrackList(tracks: tracks);
//   }
// }

// class _OfflineTab extends StatelessWidget {
//   const _OfflineTab({required this.state});

//   final MusicLibraryState state;

//   @override
//   Widget build(BuildContext context) {
//     if (state.isLoadingOffline) {
//       return const Center(child: CircularProgressIndicator());
//     }

//     if (state.permissionDenied) {
//       return _PermissionState(
//         onRetry: () {
//           context.read<MusicLibraryBloc>().add(
//             const MusicLibraryOfflineRefreshRequested(),
//           );
//         },
//       );
//     }

//     if (state.offlineTracks.isEmpty) {
//       return _EmptyState(
//         icon: Icons.download_for_offline_outlined,
//         title: 'No downloaded music found',
//         subtitle: 'Place music files on your device, then tap refresh.',
//         action: FilledButton.tonal(
//           onPressed: () {
//             context.read<MusicLibraryBloc>().add(
//               const MusicLibraryOfflineRefreshRequested(),
//             );
//           },
//           child: const Text('Refresh'),
//         ),
//       );
//     }

//     return _TrackList(tracks: state.offlineTracks);
//   }
// }

// class _TrackList extends StatelessWidget {
//   const _TrackList({required this.tracks});

//   final List<Track> tracks;

//   @override
//   Widget build(BuildContext context) {
//     return ListView.builder(
//       padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
//       itemCount: tracks.length,
//       itemBuilder: (context, index) {
//         final track = tracks[index];
//         return TrackTile(
//           track: track,
//           onTap: () {
//             context.read<PlayerBloc>().add(PlayerTrackRequested(track));
//           },
//         );
//       },
//     );
//   }
// }

// class _PermissionState extends StatelessWidget {
//   const _PermissionState({required this.onRetry});

//   final VoidCallback onRetry;

//   @override
//   Widget build(BuildContext context) {
//     return _EmptyState(
//       icon: Icons.lock_open_rounded,
//       title: 'Audio permission is required',
//       subtitle:
//           'Allow media access to load your downloaded songs, then try again.',
//       action: FilledButton.tonal(
//         onPressed: onRetry,
//         child: const Text('Retry Permission'),
//       ),
//     );
//   }
// }

// class _EmptyState extends StatelessWidget {
//   const _EmptyState({
//     required this.icon,
//     required this.title,
//     required this.subtitle,
//     this.action,
//   });

//   final IconData icon;
//   final String title;
//   final String subtitle;
//   final Widget? action;

//   @override
//   Widget build(BuildContext context) {
//     return Center(
//       child: Padding(
//         padding: const EdgeInsets.symmetric(horizontal: 24),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(icon, size: 56),
//             const SizedBox(height: 10),
//             Text(
//               title,
//               textAlign: TextAlign.center,
//               style: Theme.of(
//                 context,
//               ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
//             ),
//             const SizedBox(height: 6),
//             Text(
//               subtitle,
//               textAlign: TextAlign.center,
//               style: Theme.of(context).textTheme.bodyMedium,
//             ),
//             if (action != null) ...[const SizedBox(height: 14), action!],
//           ],
//         ),
//       ),
//     );
//   }
// }
