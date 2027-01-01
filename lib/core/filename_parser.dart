/// 从文件名解析歌手/歌名。常见格式：
/// - 歌手 - 歌名.flac
/// - 歌名 - 歌手.mp3（无法区分时按前者，属启发式）
/// - 01. 歌手 - 歌名.mp3（去音轨号）
/// - 歌名.flac（歌手未知）
library;

const audioExtensions = {
  'mp3',
  'flac',
  'm4a',
  'aac',
  'ogg',
  'opus',
  'wav',
  'ape',
  'wma',
  'aiff',
};

bool isAudioFile(String name) {
  final dot = name.lastIndexOf('.');
  if (dot < 0) return false;
  return audioExtensions.contains(name.substring(dot + 1).toLowerCase());
}

bool isLyricFile(String name) => name.toLowerCase().endsWith('.lrc');

String stripExtension(String name) {
  final dot = name.lastIndexOf('.');
  return dot > 0 ? name.substring(0, dot) : name;
}

({String artist, String title}) parseFileName(String fileName) {
  var base = stripExtension(fileName).trim();
  // 去掉开头音轨号：01. / 01 - / 01_ / [01]
  base = base.replaceFirst(RegExp(r'^\[?\d{1,3}\]?[.\-_\s]+'), '').trim();
  // 去掉尾部音质标注：[FLAC] (320k) 【无损】等
  base = base
      .replaceFirst(
        RegExp(
          r'[\[【(（][^\]】)）]*(flac|mp3|320k|无损|hi-?res|sq|hq)[^\]】)）]*[\]】)）]\s*$',
          caseSensitive: false,
        ),
        '',
      )
      .trim();
  final parts = base.split(RegExp(r'\s+-\s+|\s+–\s+|\s+—\s+'));
  if (parts.length >= 2) {
    final artist = parts.first.trim();
    final title = parts.sublist(1).join(' - ').trim();
    if (artist.isNotEmpty && title.isNotEmpty) {
      return (artist: artist, title: title);
    }
  }
  return (artist: '未知歌手', title: base.isEmpty ? fileName : base);
}

String formatBytes(int bytes) {
  if (bytes <= 0) return '';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(0)} KB';
  return '${(bytes / 1024 / 1024).toStringAsFixed(1)} MB';
}

String formatDuration(Duration d) {
  final m = d.inMinutes;
  final s = d.inSeconds % 60;
  return '$m:${s.toString().padLeft(2, '0')}';
}
