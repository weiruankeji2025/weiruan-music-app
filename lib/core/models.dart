/// 核心数据模型：与具体存储源无关。
library;

enum PlayMode { sequence, shuffle, repeatOne }

extension PlayModeLabel on PlayMode {
  String get label => switch (this) {
    PlayMode.sequence => '顺序播放',
    PlayMode.shuffle => '随机播放',
    PlayMode.repeatOne => '单曲循环',
  };
}

/// 云盘里的一个文件/文件夹条目。
class CloudEntry {
  const CloudEntry({
    required this.id,
    required this.name,
    required this.isDir,
    this.size = 0,
    this.updatedAtMs = 0,
    this.parentId = '',
  });
  final String id;
  final String name;
  final bool isDir;
  final int size;
  final int updatedAtMs;
  final String parentId;
}

/// 一首歌的元数据（只存索引，不存歌曲文件本身）。
class Track {
  const Track({
    required this.sourceId,
    required this.fileId,
    required this.fileName,
    required this.title,
    required this.artist,
    this.album = '',
    this.size = 0,
    this.folderPath = '',
    this.lyricFileId,
  });
  final String sourceId; // 如 quark
  final String fileId;
  final String fileName;
  final String title;
  final String artist;
  final String album;
  final int size;
  final String folderPath;
  final String? lyricFileId;

  String get key => '$sourceId:$fileId';

  Map<String, dynamic> toJson() => {
    'sourceId': sourceId,
    'fileId': fileId,
    'fileName': fileName,
    'title': title,
    'artist': artist,
    'album': album,
    'size': size,
    'folderPath': folderPath,
    'lyricFileId': lyricFileId,
  };

  factory Track.fromJson(Map<String, dynamic> j) => Track(
    sourceId: j['sourceId'] as String? ?? 'quark',
    fileId: j['fileId'] as String? ?? '',
    fileName: j['fileName'] as String? ?? '',
    title: j['title'] as String? ?? '',
    artist: j['artist'] as String? ?? '',
    album: j['album'] as String? ?? '',
    size: (j['size'] as num?)?.toInt() ?? 0,
    folderPath: j['folderPath'] as String? ?? '',
    lyricFileId: j['lyricFileId'] as String?,
  );
}

/// 播放直链 + 必要请求头（夸克直链需要 Cookie/Referer/UA）。
class StreamLink {
  const StreamLink(this.url, {this.headers = const {}});
  final String url;
  final Map<String, String> headers;
}
