/// 曲库索引构建：递归扫描结果 -> Track 列表（纯逻辑，可单测）。
library;

import 'filename_parser.dart';
import 'models.dart';

class ScannedFile {
  const ScannedFile(this.entry, this.folderPath);
  final CloudEntry entry;
  final String folderPath;
}

/// 把扫描到的文件转成曲目：只留音频、按 fileId 去重、
/// 同目录同名 .lrc 匹配为歌词、按歌手+歌名排序。
List<Track> buildLibrary(String sourceId, List<ScannedFile> files) {
  // 歌词索引：目录路径 + 去扩展名小写 -> fileId
  final lyrics = <String, String>{};
  for (final f in files) {
    if (!f.entry.isDir && isLyricFile(f.entry.name)) {
      final key =
          '${f.folderPath}/${stripExtension(f.entry.name).toLowerCase()}';
      lyrics[key] = f.entry.id;
    }
  }
  final seen = <String>{};
  final tracks = <Track>[];
  for (final f in files) {
    final e = f.entry;
    if (e.isDir || !isAudioFile(e.name)) continue;
    if (!seen.add(e.id)) continue;
    final parsed = parseFileName(e.name);
    final lyricKey = '${f.folderPath}/${stripExtension(e.name).toLowerCase()}';
    tracks.add(
      Track(
        sourceId: sourceId,
        fileId: e.id,
        fileName: e.name,
        title: parsed.title,
        artist: parsed.artist,
        size: e.size,
        album: f.folderPath.split('/').last,
        folderPath: f.folderPath,
        lyricFileId: lyrics[lyricKey],
      ),
    );
  }
  tracks.sort((a, b) {
    final c = a.artist.compareTo(b.artist);
    return c != 0 ? c : a.title.compareTo(b.title);
  });
  return tracks;
}

List<Track> searchTracks(List<Track> tracks, String query) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return tracks;
  return tracks
      .where(
        (t) =>
            t.title.toLowerCase().contains(q) ||
            t.artist.toLowerCase().contains(q) ||
            t.fileName.toLowerCase().contains(q),
      )
      .toList();
}
