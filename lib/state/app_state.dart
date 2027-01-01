/// 本地状态：曲库索引缓存、音乐文件夹、播放模式。
/// 只存元数据，不存歌曲。夸克 Cookie 走系统安全存储
/// （flutter_secure_storage：安卓 Keystore / Windows DPAPI），
/// 不写明文文件、不进日志。
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path_provider/path_provider.dart';

import '../core/models.dart';

class AppState {
  AppState._(this._dir);
  final Directory _dir;
  static const _secure = FlutterSecureStorage();

  List<Track> tracks = [];
  String? musicFolderId;
  String musicFolderName = '';
  PlayMode playMode = PlayMode.sequence;
  ThemeMode themeMode = ThemeMode.system;
  DateTime? lastScanAt;

  File get _file => File('${_dir.path}/weiruan-music-state.json');

  static Future<AppState> load() async {
    final dir = await getApplicationSupportDirectory();
    final state = AppState._(dir);
    try {
      if (await state._file.exists()) {
        final j = jsonDecode(
          await state._file.readAsString(),
        ) as Map<String, dynamic>;
        state.tracks = (j['tracks'] as List? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(Track.fromJson)
            .toList();
        state.musicFolderId = j['musicFolderId'] as String?;
        state.musicFolderName = j['musicFolderName'] as String? ?? '';
        state.playMode = PlayMode.values.firstWhere(
          (m) => m.name == j['playMode'],
          orElse: () => PlayMode.sequence,
        );
        state.themeMode = ThemeMode.values.firstWhere(
          (m) => m.name == j['themeMode'],
          orElse: () => ThemeMode.system,
        );
        final scan = j['lastScanAt'] as String?;
        state.lastScanAt = scan == null ? null : DateTime.tryParse(scan);
      }
    } catch (_) {
      // 状态文件损坏时从空开始，不崩溃。
    }
    return state;
  }

  Future<void> save() async {
    await _file.writeAsString(
      jsonEncode({
        'tracks': tracks.map((t) => t.toJson()).toList(),
        'musicFolderId': musicFolderId,
        'musicFolderName': musicFolderName,
        'playMode': playMode.name,
        'themeMode': themeMode.name,
        'lastScanAt': lastScanAt?.toIso8601String(),
      }),
    );
  }

  Future<String?> readCookie() => _secure.read(key: 'quark_cookie');
  Future<void> saveCookie(String cookie) =>
      _secure.write(key: 'quark_cookie', value: cookie);
  Future<void> clearCookie() => _secure.delete(key: 'quark_cookie');
}
