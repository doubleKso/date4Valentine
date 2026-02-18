import 'package:flutter/material.dart';

import '../../domain/entities/track.dart';

class TrackTile extends StatelessWidget {
  const TrackTile({
    super.key,
    required this.track,
    required this.onTap,
    this.onFavoriteTap,
    this.onAddToPlaylistTap,
    this.onDownloadTap,
    this.isFavorite = false,
    this.isDownloaded = false,
    this.downloadProgress,
  });

  final Track track;
  final VoidCallback onTap;
  final VoidCallback? onFavoriteTap;
  final VoidCallback? onAddToPlaylistTap;
  final VoidCallback? onDownloadTap;
  final bool isFavorite;
  final bool isDownloaded;
  final double? downloadProgress;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              _Artwork(track: track),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      track.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      track.artist,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        _Pill(
                          label: _sourceLabel(track.source),
                          color: _sourceColor(colorScheme, track.source),
                        ),
                        _Pill(
                          label: _formatDuration(track.duration),
                          color: colorScheme.secondary,
                        ),
                        if (isDownloaded)
                          _Pill(
                            label: 'Saved Offline',
                            color: colorScheme.primary,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _TrackActions(
                onFavoriteTap: onFavoriteTap,
                onAddToPlaylistTap: onAddToPlaylistTap,
                onDownloadTap: onDownloadTap,
                isFavorite: isFavorite,
                isDownloaded: isDownloaded,
                downloadProgress: downloadProgress,
                primaryColor: colorScheme.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _sourceLabel(TrackSource source) {
    switch (source) {
      case TrackSource.online:
        return 'Online';
      case TrackSource.device:
        return 'Device';
      case TrackSource.downloaded:
        return 'Downloaded';
    }
  }

  Color _sourceColor(ColorScheme scheme, TrackSource source) {
    switch (source) {
      case TrackSource.online:
        return scheme.primary;
      case TrackSource.device:
        return scheme.tertiary;
      case TrackSource.downloaded:
        return scheme.secondary;
    }
  }

  String _formatDuration(Duration duration) {
    if (duration == Duration.zero) return '--:--';
    final mins = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final secs = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    final hours = duration.inHours;

    if (hours > 0) {
      return '$hours:$mins:$secs';
    }

    return '$mins:$secs';
  }
}

class _TrackActions extends StatelessWidget {
  const _TrackActions({
    required this.onFavoriteTap,
    required this.onAddToPlaylistTap,
    required this.onDownloadTap,
    required this.isFavorite,
    required this.isDownloaded,
    required this.downloadProgress,
    required this.primaryColor,
  });

  final VoidCallback? onFavoriteTap;
  final VoidCallback? onAddToPlaylistTap;
  final VoidCallback? onDownloadTap;
  final bool isFavorite;
  final bool isDownloaded;
  final double? downloadProgress;
  final Color primaryColor;

  @override
  Widget build(BuildContext context) {
    final isDownloading = downloadProgress != null;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.play_circle_fill_rounded, color: primaryColor),
        const SizedBox(height: 4),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: isFavorite ? 'Unfavorite' : 'Add favorite',
              visualDensity: VisualDensity.compact,
              onPressed: onFavoriteTap,
              icon: Icon(
                isFavorite
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                color: isFavorite ? Colors.redAccent : primaryColor,
              ),
            ),
            IconButton(
              tooltip: 'Add to playlist',
              visualDensity: VisualDensity.compact,
              onPressed: onAddToPlaylistTap,
              icon: Icon(Icons.playlist_add_rounded, color: primaryColor),
            ),
            if (isDownloading)
              SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(
                  value: downloadProgress,
                  strokeWidth: 2.4,
                ),
              )
            else
              IconButton(
                tooltip: isDownloaded ? 'Downloaded' : 'Download',
                visualDensity: VisualDensity.compact,
                onPressed: isDownloaded ? null : onDownloadTap,
                icon: Icon(
                  isDownloaded
                      ? Icons.check_circle_rounded
                      : Icons.download_rounded,
                  color: isDownloaded ? Colors.green : primaryColor,
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _Artwork extends StatelessWidget {
  const _Artwork({required this.track});

  final Track track;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    final placeholder = Container(
      height: 58,
      width: 58,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          colors: [colorScheme.primary, colorScheme.tertiary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: const Icon(Icons.music_note_rounded, color: Colors.white),
    );

    final url = track.thumbnailUrl;
    if (url == null || url.isEmpty) {
      return placeholder;
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Image.network(
        url,
        width: 58,
        height: 58,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => placeholder,
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: color,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
