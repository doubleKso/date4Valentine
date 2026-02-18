import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../../domain/entities/track.dart';
import 'youtube_music_data_source.dart';

class TrackDownloadDataSource {
  TrackDownloadDataSource(this._youtubeDataSource);

  final YouTubeMusicDataSource _youtubeDataSource;

  Future<Track> downloadTrackAsHiResMp3(
    Track track, {
    void Function(double progress)? onProgress,
  }) async {
    if (track.source != TrackSource.online) {
      throw Exception('Only online tracks can be downloaded.');
    }

    final streamInfo = await _youtubeDataSource.getHighestBitrateAudioStream(
      track.id,
    );
    if (streamInfo == null) {
      throw Exception('No audio stream found for this track.');
    }

    final downloadDir = await _getDownloadDirectory();
    final fileToken = _sanitizeFileName('${track.id}-${track.title}');
    final fileExtension = streamInfo.container.name;
    final outputPath = '${downloadDir.path}/$fileToken.$fileExtension';

    final outputFile = File(outputPath);
    if (await outputFile.exists()) {
      onProgress?.call(1);
      return track.copyWith(
        localPath: outputPath,
        source: TrackSource.downloaded,
        downloadedAt: DateTime.now(),
      );
    }

    onProgress?.call(0.02);

    final sink = outputFile.openWrite();
    try {
      final stream = _youtubeDataSource.getAudioStream(streamInfo);
      final totalBytes = streamInfo.size.totalBytes;
      var downloadedBytes = 0;

      await for (final chunk in stream) {
        sink.add(chunk);
        downloadedBytes += chunk.length;

        if (totalBytes > 0) {
          final ratio = (downloadedBytes / totalBytes).clamp(0, 1);
          onProgress?.call(ratio * 0.98);
        }
      }
    } catch (error) {
      await sink.close();
      if (await outputFile.exists()) {
        await outputFile.delete();
      }
      throw Exception('Failed to download track: $error');
    }

    await sink.close();
    onProgress?.call(1.0);

    return track.copyWith(
      localPath: outputPath,
      source: TrackSource.downloaded,
      downloadedAt: DateTime.now(),
      streamUrl: null,
    );
  }

  Future<Directory> _getDownloadDirectory() async {
    final baseDir = await getApplicationDocumentsDirectory();
    final folder = Directory('${baseDir.path}/jamjar_downloads');

    if (!await folder.exists()) {
      await folder.create(recursive: true);
    }

    return folder;
  }

  String _sanitizeFileName(String value) {
    return value
        .replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_')
        .replaceAll(RegExp(r'_+'), '_')
        .toLowerCase();
  }
}
