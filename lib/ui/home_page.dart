/// 主页：曲库列表 + 搜索 + 底部播放条。
library;

import 'package:flutter/material.dart';

import '../core/filename_parser.dart';
import '../core/library_index.dart';
import '../core/models.dart';
import '../player/player_controller.dart';
import 'theme.dart';

class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    required this.tracks,
    required this.controller,
    required this.loggedIn,
    required this.musicFolderName,
    required this.scanning,
    required this.scanStatus,
    required this.onPickFolder,
    required this.onRescan,
    required this.onOpenSettings,
    required this.onOpenNowPlaying,
  });
  final List<Track> tracks;
  final PlayerController controller;
  final bool loggedIn;
  final String musicFolderName;
  final bool scanning;
  final String scanStatus;
  final VoidCallback onPickFolder;
  final VoidCallback onRescan;
  final VoidCallback onOpenSettings;
  final VoidCallback onOpenNowPlaying;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final tracks = searchTracks(widget.tracks, _query);
    return Scaffold(
      appBar: AppBar(
        title: const Text('威软音乐'),
        actions: [
          IconButton(
            icon: const Icon(Icons.folder_open),
            tooltip: '选择音乐文件夹',
            onPressed: widget.loggedIn ? widget.onPickFolder : null,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: '重新扫描',
            onPressed: widget.loggedIn && !widget.scanning
                ? widget.onRescan
                : null,
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: '设置',
            onPressed: widget.onOpenSettings,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: '搜索歌名 / 歌手',
                border: OutlineInputBorder(),
                isDense: true,
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          if (widget.scanning)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: Text(widget.scanStatus)),
                ],
              ),
            ),
          Expanded(
            child: AnimatedBuilder(
              animation: widget.controller,
              builder: (context, _) => _body(tracks),
            ),
          ),
          _bottomBar(),
        ],
      ),
    );
  }

  Widget _body(List<Track> tracks) {
    if (!widget.loggedIn) {
      return _empty(
        Icons.cloud_off,
        '先登录夸克网盘',
        '点右上角设置，粘贴夸克 Cookie 登录；\n歌曲存在你的夸克网盘里，本地不存歌。',
        FilledButton(
          onPressed: widget.onOpenSettings,
          child: const Text('去登录'),
        ),
      );
    }
    if (widget.tracks.isEmpty) {
      return _empty(
        Icons.library_music,
        widget.musicFolderName.isEmpty ? '还没选音乐文件夹' : '曲库是空的',
        '把歌曲上传到夸克网盘后，选定文件夹扫描建库。',
        FilledButton(
          onPressed: widget.onPickFolder,
          child: const Text('选择音乐文件夹'),
        ),
      );
    }
    if (tracks.isEmpty) {
      return const Center(child: Text('没有搜到匹配的歌曲'));
    }
    return ListView.builder(
      itemCount: tracks.length,
      itemBuilder: (context, i) {
        final t = tracks[i];
        final isCurrent = widget.controller.current?.key == t.key;
        return ListTile(
          leading: CoverPlaceholder(seed: t.artist, label: t.title),
          title: Text(
            t.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: isCurrent ? brandRed : null,
              fontWeight: isCurrent ? FontWeight.bold : null,
            ),
          ),
          subtitle: Text(
            '${t.artist}${t.size > 0 ? ' · ${formatBytes(t.size)}' : ''}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: isCurrent
              ? const Icon(Icons.equalizer, color: brandRed)
              : null,
          onTap: () => widget.controller.playQueue(tracks, i),
        );
      },
    );
  }

  Widget _empty(IconData icon, String title, String desc, Widget action) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              desc,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 16),
            action,
          ],
        ),
      ),
    );
  }

  Widget _bottomBar() {
    final c = widget.controller;
    return AnimatedBuilder(
      animation: c,
      builder: (context, _) {
        final track = c.current;
        if (track == null) return const SizedBox.shrink();
        return Material(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          child: ListTile(
            leading: CoverPlaceholder(
              seed: track.artist,
              label: track.title,
              size: 44,
            ),
            title: Text(
              track.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Text(
              c.error != null ? c.error! : track.artist,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: c.error != null ? Colors.redAccent : null,
              ),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.skip_previous),
                  onPressed: c.previous,
                ),
                IconButton(
                  icon: Icon(c.player.playing ? Icons.pause : Icons.play_arrow),
                  onPressed: c.toggle,
                ),
                IconButton(
                  icon: const Icon(Icons.skip_next),
                  onPressed: c.next,
                ),
              ],
            ),
            onTap: widget.onOpenNowPlaying,
          ),
        );
      },
    );
  }
}
