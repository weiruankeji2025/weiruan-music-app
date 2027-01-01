/// 威软音乐 v0.1.0 入口：Windows / 安卓（鸿蒙为 harmony/ 原生骨架）。
library;

import 'dart:io' show Platform;

import 'package:audio_session/audio_session.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/material.dart';

import 'core/library_index.dart';
import 'player/audio_handler.dart';
import 'player/player_controller.dart';
import 'sources/quark/quark_api.dart';
import 'sources/quark/quark_source.dart';
import 'state/app_state.dart';
import 'ui/folder_picker_page.dart';
import 'ui/home_page.dart';
import 'ui/now_playing_page.dart';
import 'ui/settings_page.dart';
import 'ui/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    final session = await AudioSession.instance;
    await session.configure(const AudioSessionConfiguration.music());
  } catch (_) {}
  runApp(const WeiruanMusicApp());
}

class WeiruanMusicApp extends StatefulWidget {
  const WeiruanMusicApp({super.key});
  @override
  State<WeiruanMusicApp> createState() => _WeiruanMusicAppState();
}

class _WeiruanMusicAppState extends State<WeiruanMusicApp> {
  AppState? _state;
  late final QuarkSource _source;
  late final PlayerController _controller;
  bool _scanning = false;
  String _scanStatus = '';

  @override
  void initState() {
    super.initState();
    _source = QuarkSource(QuarkApi(''));
    _controller = PlayerController(_source)..init();
    _boot();
  }

  Future<void> _boot() async {
    final state = await AppState.load();
    final cookie = await state.readCookie();
    if (cookie != null && cookie.isNotEmpty) {
      _source.cookie = cookie;
    }
    _controller.mode = state.playMode;
    _controller.onModeChanged = (mode) async {
      state.playMode = mode;
      await state.save();
    };
    if (!mounted) return;
    setState(() => _state = state);
    if (Platform.isAndroid) {
      // 安卓 13+ 通知栏控制需运行时权限；拒绝不影响播放本身。
      try {
        await Permission.notification.request();
      } catch (_) {}
    }
    await initAudioService(_controller);
  }

  Future<void> _pickFolder(BuildContext context) async {
    final picked = await Navigator.push<(String, String)>(
      context,
      MaterialPageRoute(builder: (_) => FolderPickerPage(source: _source)),
    );
    if (picked == null || _state == null) return;
    _state!.musicFolderId = picked.$1;
    _state!.musicFolderName = picked.$2;
    await _state!.save();
    await _scan();
  }

  Future<void> _scan() async {
    final state = _state;
    if (state == null || state.musicFolderId == null || _scanning) return;
    setState(() {
      _scanning = true;
      _scanStatus = '正在扫描「${state.musicFolderName}」…';
    });
    try {
      final files = await _source.scanRecursive(
        state.musicFolderId!,
        state.musicFolderName,
        onProgress: (folders, found) {
          if (mounted) {
            setState(() => _scanStatus = '已扫 $folders 个文件夹，找到 $found 个文件…');
          }
        },
      );
      state.tracks = buildLibrary(_source.id, files);
      state.lastScanAt = DateTime.now();
      await state.save();
      if (mounted) {
        setState(() => _scanStatus = '扫描完成，共 ${state.tracks.length} 首');
      }
    } catch (e) {
      if (mounted) setState(() => _scanStatus = '扫描失败：$e');
    } finally {
      if (mounted) setState(() => _scanning = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '威软音乐',
      theme: musicLightTheme(),
      darkTheme: musicDarkTheme(),
      themeMode: _state?.themeMode ?? ThemeMode.system,
      home: _state == null
          ? const Scaffold(body: Center(child: CircularProgressIndicator()))
          : Builder(
              builder: (context) {
                return HomePage(
                  tracks: _state!.tracks,
                  controller: _controller,
                  loggedIn: _source.isLoggedIn,
                  musicFolderName: _state!.musicFolderName,
                  scanning: _scanning,
                  scanStatus: _scanStatus,
                  onPickFolder: () => _pickFolder(context),
                  onRescan: _scan,
                  onOpenSettings: () => _openSettings(context),
                  onOpenNowPlaying: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => NowPlayingPage(
                        controller: _controller,
                        source: _source,
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }

  void _openSettings(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SettingsPage(
          loggedIn: _source.isLoggedIn,
          onSaveCookie: (cookie) async {
            _source.cookie = cookie;
            await _state!.saveCookie(cookie);
            if (mounted) setState(() {});
          },
          onVerify: () async {
            await _source.verifyLogin();
            return '登录有效，可以去选音乐文件夹了';
          },
          themeMode: _state!.themeMode,
          onThemeModeChanged: (mode) async {
            _state!.themeMode = mode;
            await _state!.save();
            if (mounted) setState(() {});
          },
          onLogout: () async {
            _source.cookie = '';
            await _state!.clearCookie();
            if (mounted) setState(() {});
          },
        ),
      ),
    );
  }
}
