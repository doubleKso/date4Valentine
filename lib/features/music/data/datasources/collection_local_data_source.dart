import 'dart:convert';
import 'dart:io';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/playlist.dart';
import '../../domain/entities/track.dart';

class CollectionLocalDataSource {
  CollectionLocalDataSource(this._preferences);

  final SharedPreferences _preferences;

  static const _favoritesKey = 'music.favorites.v1';
  static const _playlistsKey = 'music.playlists.v1';
  static const _downloadsKey = 'music.downloads.v1';

  Future<List<Track>> getDownloadedTracks() async {
    final tracks = _readTracks(_downloadsKey)
        .where((track) => _fileExists(track.localPath))
        .map((track) => track.copyWith(source: TrackSource.downloaded))
        .toList();

    // Clean invalid file references from persistence.
    final validMaps = tracks.map((track) => track.toMap()).toList();
    await _preferences.setString(_downloadsKey, jsonEncode(validMaps));

    return tracks;
  }

  Future<void> saveDownloadedTrack(Track track) async {
    final existing = _readTracks(_downloadsKey);
    final withoutSame = existing.where((item) => item.id != track.id).toList();
    final next = [
      ...withoutSame,
      track.copyWith(source: TrackSource.downloaded),
    ];
    await _writeTracks(_downloadsKey, next);
  }

  Future<List<Track>> getFavoriteTracks() async {
    return _readTracks(_favoritesKey);
  }

  Future<void> toggleFavoriteTrack(Track track) async {
    final favorites = _readTracks(_favoritesKey);
    final alreadyFavorite = favorites.any((item) => item.id == track.id);
    final updated = alreadyFavorite
        ? favorites.where((item) => item.id != track.id).toList()
        : [...favorites, track];
    await _writeTracks(_favoritesKey, updated);
  }

  Future<List<Playlist>> getPlaylists() async {
    final raw = _preferences.getString(_playlistsKey);
    if (raw == null || raw.isEmpty) {
      return const [];
    }

    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .whereType<Map>()
        .map((map) => Playlist.fromMap(Map<String, dynamic>.from(map)))
        .toList();
  }

  Future<void> createPlaylist(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw Exception('Playlist name cannot be empty.');
    }

    final playlists = await getPlaylists();
    final exists = playlists.any(
      (playlist) => playlist.name.toLowerCase() == trimmed.toLowerCase(),
    );

    if (exists) {
      throw Exception('Playlist with this name already exists.');
    }

    final id =
        '${DateTime.now().millisecondsSinceEpoch}-${trimmed.toLowerCase().replaceAll(' ', '-')}';

    final next = [
      ...playlists,
      Playlist(
        id: id,
        name: trimmed,
        tracks: const [],
        createdAt: DateTime.now(),
      ),
    ];

    await _writePlaylists(next);
  }

  Future<void> addTrackToPlaylist({
    required String playlistId,
    required Track track,
  }) async {
    final playlists = await getPlaylists();
    final next = playlists.map((playlist) {
      if (playlist.id != playlistId) {
        return playlist;
      }

      final hasTrack = playlist.tracks.any((item) => item.id == track.id);
      if (hasTrack) {
        return playlist;
      }

      return playlist.copyWith(tracks: [...playlist.tracks, track]);
    }).toList();

    await _writePlaylists(next);
  }

  Future<void> removeTrackFromPlaylist({
    required String playlistId,
    required String trackId,
  }) async {
    final playlists = await getPlaylists();
    final next = playlists.map((playlist) {
      if (playlist.id != playlistId) {
        return playlist;
      }

      return playlist.copyWith(
        tracks: playlist.tracks.where((track) => track.id != trackId).toList(),
      );
    }).toList();

    await _writePlaylists(next);
  }

  List<Track> _readTracks(String key) {
    final raw = _preferences.getString(key);
    if (raw == null || raw.isEmpty) {
      return const [];
    }

    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .whereType<Map>()
        .map((map) => Track.fromMap(Map<String, dynamic>.from(map)))
        .toList();
  }

  Future<void> _writeTracks(String key, List<Track> tracks) async {
    final payload = tracks.map((track) => track.toMap()).toList();
    await _preferences.setString(key, jsonEncode(payload));
  }

  Future<void> _writePlaylists(List<Playlist> playlists) async {
    final payload = playlists.map((playlist) => playlist.toMap()).toList();
    await _preferences.setString(_playlistsKey, jsonEncode(payload));
  }

  bool _fileExists(String? path) {
    if (path == null || path.isEmpty) {
      return false;
    }

    return File(path).existsSync();
  }
}
