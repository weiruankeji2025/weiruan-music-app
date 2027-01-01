/// 夸克存储源：MusicSource 的 v0.1.0 唯一实现。
library;

import '../../core/library_index.dart';
import '../../core/models.dart';
import '../music_source.dart';
import 'quark_api.dart';

class QuarkSource implements MusicSource {
  QuarkSource(this._api);
  final QuarkApi _api;

  @override
  String get id => 'quark';
  @override
  String get displayName => '夸克网盘';
  @override
  bool get isLoggedIn => _api.cookie.trim().isNotEmpty;
  @override
  String get rootFolderId => '0';

  set cookie(String value) => _api.cookie = value.trim();
  String get cookie => _api.cookie;

  @override
  Future<void> verifyLogin() => _api.verify();

  @override
  Future<List<CloudEntry>> listFolder(String folderId) =>
      _api.listAll(folderId);

  @override
  Future<List<ScannedFile>> scanRecursive(
    String folderId,
    String folderPath, {
    void Function(int scannedFolders, int foundFiles)? onProgress,
  }) async {
    final result = <ScannedFile>[];
    final queue = <(String, String)>[(folderId, folderPath)];
    var scanned = 0;
    while (queue.isNotEmpty) {
      final (id, path) = queue.removeAt(0);
      final entries = await _api.listAll(id);
      scanned++;
      for (final e in entries) {
        if (e.isDir) {
          queue.add((e.id, path.isEmpty ? e.name : '$path/${e.name}'));
        } else {
          result.add(ScannedFile(e, path));
        }
      }
      onProgress?.call(scanned, result.length);
      // 接口有限速（成熟实现约 1 请求/秒），扫描时主动放慢防风控。
      await Future<void>.delayed(const Duration(milliseconds: 300));
    }
    return result;
  }

  @override
  Future<StreamLink> streamLink(String fileId) => _api.downloadLink(fileId);

  @override
  Future<String> fetchText(String fileId) => _api.fetchText(fileId);
}
