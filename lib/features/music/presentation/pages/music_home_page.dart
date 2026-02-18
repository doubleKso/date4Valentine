import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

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
      length: 2,
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFFFF7F4), Color(0xFFFFEEF6), Color(0xFFFFF9E7)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                _Header(searchController: _searchController),
                const SizedBox(height: 12),
                const _TopTabBar(),
                const SizedBox(height: 8),
                Expanded(
                  child: BlocBuilder<MusicLibraryBloc, MusicLibraryState>(
                    builder: (context, state) {
                      return TabBarView(
                        children: [
                          _OnlineTab(state: state),
                          _OfflineTab(state: state),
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
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.searchController});

  final TextEditingController searchController;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'BopBox',
            style: Theme.of(
              context,
            ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900),
          ),
          Text(
            'Online from YouTube + Offline downloads',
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
                    hintText: 'Search YouTube Music style tracks',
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
          Tab(text: 'Downloaded'),
        ],
      ),
    );
  }
}

class _OnlineTab extends StatelessWidget {
  const _OnlineTab({required this.state});

  final MusicLibraryState state;

  @override
  Widget build(BuildContext context) {
    if (state.isSearching) {
      return const Center(child: CircularProgressIndicator());
    }

    final tracks = state.onlineTracks;
    if (tracks.isEmpty) {
      return const _EmptyState(
        icon: Icons.travel_explore_rounded,
        title: 'Search for a song online',
        subtitle: 'Type keywords above and tap Go.',
      );
    }

    return _TrackList(tracks: tracks);
  }
}

class _OfflineTab extends StatelessWidget {
  const _OfflineTab({required this.state});

  final MusicLibraryState state;

  @override
  Widget build(BuildContext context) {
    if (state.isLoadingOffline) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.permissionDenied) {
      return _PermissionState(
        onRetry: () {
          context.read<MusicLibraryBloc>().add(
            const MusicLibraryOfflineRefreshRequested(),
          );
        },
      );
    }

    if (state.offlineTracks.isEmpty) {
      return _EmptyState(
        icon: Icons.download_for_offline_outlined,
        title: 'No downloaded music found',
        subtitle: 'Place music files on your device, then tap refresh.',
        action: FilledButton.tonal(
          onPressed: () {
            context.read<MusicLibraryBloc>().add(
              const MusicLibraryOfflineRefreshRequested(),
            );
          },
          child: const Text('Refresh'),
        ),
      );
    }

    return _TrackList(tracks: state.offlineTracks);
  }
}

class _TrackList extends StatelessWidget {
  const _TrackList({required this.tracks});

  final List<Track> tracks;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      itemCount: tracks.length,
      itemBuilder: (context, index) {
        final track = tracks[index];
        return TrackTile(
          track: track,
          onTap: () {
            context.read<PlayerBloc>().add(PlayerTrackRequested(track));
          },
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
