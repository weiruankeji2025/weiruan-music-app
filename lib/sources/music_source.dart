/// 存储源抽象层。
///
/// v0.1.0 只实现夸克（sources/quark/）。阿里云盘/百度网盘/115/
/// WebDAV/本地文件夹后续按同一接口接入，这里只定义接口，
/// 不写假实现。
library;

import '../core/library_index.dart';
import '../core/models.dart';

abstract class MusicSource {
  String get id;
  String get displayName;

  /// 是否已配置登录态。
  bool get isLoggedIn;

  /// 验证登录态是否有效（失效抛 SourceAuthException）。
  Future<void> verifyLogin();

  /// 列目录（folderId 为根目录标识时列根目录）。
  Future<List<CloudEntry>> listFolder(String folderId);

  String get rootFolderId;

  /// 递归扫描文件夹下全部文件（音频+歌词），回调报告进度。
  Future<List<ScannedFile>> scanRecursive(
    String folderId,
    String folderPath, {
    void Function(int scannedFolders, int foundFiles)? onProgress,
  });

  /// 取播放/下载直链（含必要请求头）。直链有有效期，点播时现取。
  Future<StreamLink> streamLink(String fileId);

  /// 拉取小文件文本（歌词 .lrc）。
  Future<String> fetchText(String fileId);
}

class SourceAuthException implements Exception {
  SourceAuthException(this.message);
  final String message;
  @override
  String toString() => message;
}

class SourceException implements Exception {
  SourceException(this.message);
  final String message;
  @override
  String toString() => message;
}
