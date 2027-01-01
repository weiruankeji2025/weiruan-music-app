/// 播放页：封面占位、歌词（同目录 .lrc）、进度、控制、模式。
library;

import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

import '../core/filename_parser.dart';
import '../core/lyrics.dart';
import '../core/models.dart';
import '../player/player_controller.dart';
import '../sources/music_source.dart';
import 'theme.dart';

class NowPlayingPage extends StatefulWidget {
  const NowPlayingPage({
    super.key,
    required this.controller,
    required this.source,
  });
  final PlayerController controller;
  final MusicSource source;

  @override
  State<NowPlayingPage> createState() => _NowPlayingPageState();
}

class _NowPlayingPageState extends State<NowPlayingPage> {
  List<LyricLine> _lyrics = [];
  String? _lyricForKey;
  bool _lyricLoading = false;

  Future<void> _loadLyrics(Track track) async {
    if (_lyricForKey == track.key) return;
    _lyricForKey = track.key;
    _lyrics = [];
    if (track.lyricFileId == null) return;
    setState(() => _lyricLoading = true);
    try {
      final text = await widget.source.fetchText(track.lyricFileId!);
      if (!mounted || _lyricForKey != track.key) return;
      setState(() => _lyrics = parseLrc(text));
    } catch (_) {
      // 歌词拉取失败不打扰播放。
    } finally {
      if (mounted) setState(() => _lyricLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    return Scaffold(
      appBar: AppBar(title: const Text('正在播放')),
      body: AnimatedBuilder(
        animation: c,
        builder: (context, _) {
          final track = c.current;
          if (track == null) {
            return const Center(child: Text('还没有播放的歌曲'));
          }
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _loadLyrics(track);
          });
          return Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                CoverPlaceholder(
                  seed: track.artist,
                  label: track.title,
                  size: 220,
                ),
                const SizedBox(height: 24),
                Text(
                  track.title,
                  style: Theme.of(context).textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(track.artist, style: const TextStyle(color: Colors.grey)),
                const SizedBox(height: 16),
                if (c.error != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      c.error!,
                      style: const TextStyle(color: Colors.redAccent),
                      textAlign: TextAlign.center,
                    ),
                  ),
                Expanded(child: _lyricView(c)),
                _progressBar(c),
                _controls(c),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _lyricView(PlayerController c) {
    if (_lyricLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_lyrics.isEmpty) {
      return const Center(
        child: Text(
          '暂无歌词（把同名 .lrc 放到歌曲同目录即可显示）',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }
    return StreamBuilder<Duration>(
      stream: c.player.positionStream,
      builder: (context, snap) {
        final pos = snap.data ?? Duration.zero;
        final idx = currentLyricIndex(_lyrics, pos);
        final start = (idx - 2).clamp(0, _lyrics.length);
        final end = (idx + 4).clamp(0, _lyrics.length);
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = start; i < end; i++)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text(
                  _lyrics[i].text,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: i == idx ? 18 : 14,
                    fontWeight: i == idx ? FontWeight.bold : FontWeight.normal,
                    color: i == idx ? brandRed : Colors.grey,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _progressBar(PlayerController c) {
    return StreamBuilder<Duration>(
      stream: c.player.positionStream,
      builder: (context, snap) {
        final pos = snap.data ?? Duration.zero;
        final dur = c.player.duration ?? Duration.zero;
        return Column(
          children: [
            Slider(
              value: dur.inMilliseconds == 0
                  ? 0
                  : (pos.inMilliseconds / dur.inMilliseconds).clamp(0.0, 1.0),
              onChanged: dur.inMilliseconds == 0
                  ? null
                  : (v) => c.player.seek(
                      Duration(milliseconds: (v * dur.inMilliseconds).round()),
                    ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [Text(formatDuration(pos)), Text(formatDuration(dur))],
            ),
          ],
        );
      },
    );
  }

  Widget _controls(PlayerController c) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        IconButton(
          icon: Icon(switch (c.mode) {
            PlayMode.sequence => Icons.repeat,
            PlayMode.shuffle => Icons.shuffle,
            PlayMode.repeatOne => Icons.repeat_one,
          }),
          tooltip: c.mode.label,
          onPressed: () {
            final next =
                PlayMode.values[(c.mode.index + 1) % PlayMode.values.length];
            c.setMode(next);
          },
        ),
        IconButton(
          iconSize: 40,
          icon: const Icon(Icons.skip_previous),
          onPressed: c.previous,
        ),
        StreamBuilder<PlayerState>(
          stream: c.player.playerStateStream,
          builder: (context, snap) {
            final playing = snap.data?.playing ?? false;
            return IconButton(
              iconSize: 64,
              icon: Icon(
                c.loading
                    ? Icons.hourglass_top
                    : playing
                    ? Icons.pause_circle_filled
                    : Icons.play_circle_filled,
              ),
              onPressed: c.loading ? null : c.toggle,
            );
          },
        ),
        IconButton(
          iconSize: 40,
          icon: const Icon(Icons.skip_next),
          onPressed: c.next,
        ),
        IconButton(
          icon: const Icon(Icons.queue_music),
          tooltip: '播放队列',
          onPressed: () => _showQueue(context, c),
        ),
      ],
    );
  }

  void _showQueue(BuildContext context, PlayerController c) {
    showModalBottomSheet<void>(
      context: context,
      builder: (context) => ListView.builder(
        itemCount: c.queue.length,
        itemBuilder: (context, i) {
          final t = c.queue[i];
          final isCurrent = i == c.currentIndex;
          return ListTile(
            leading: Icon(
              isCurrent ? Icons.equalizer : Icons.music_note,
              color: isCurrent ? brandRed : null,
            ),
            title: Text(
              t.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: isCurrent ? brandRed : null,
                fontWeight: isCurrent ? FontWeight.bold : null,
              ),
            ),
            subtitle: Text(t.artist, maxLines: 1, overflow: TextOverflow.ellipsis),
            onTap: () {
              Navigator.pop(context);
              c.playAtIndex(i);
            },
          );
        },
      ),
    );
  }
}
