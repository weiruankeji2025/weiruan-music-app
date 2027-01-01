/// 播放控制：just_audio 单曲串流 + 手动队列。
///
/// 不用 ConcatenatingAudioSource 预取全部直链：夸克直链有有效期，
/// 点播/切歌时现取。播放完成按模式决定下一首。
library;

import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

import '../core/models.dart';
import '../sources/music_source.dart';

class PlayerController extends ChangeNotifier {
  PlayerController(this._source);
  final MusicSource _source;
  // useProxyForRequestHeaders:false 走平台原生请求头（安卓 ExoPlayer
  // DefaultHttpDataSource）。默认 true 时 just_audio 在本机起明文 HTTP
  // 代理转发带头请求，安卓默认禁明文流量，代理被系统拦截，
  // 真机报 (0) Source error、进度 0:00（v0.1.1 guo 实测）。
  final AudioPlayer player = AudioPlayer(useProxyForRequestHeaders: false);
  final _random = Random();

  List<Track> queue = [];
  int currentIndex = -1;
  PlayMode mode = PlayMode.sequence;
  bool loading = false;
  String? error;

  /// 锁屏/通知栏元数据同步回调（audio_handler 注入）。
  void Function(Track? track)? onTrackChanged;

  /// 播放模式变更回调（持久化用）。
  void Function(PlayMode mode)? onModeChanged;
  int _playGeneration = 0;

  Track? get current => (currentIndex >= 0 && currentIndex < queue.length)
      ? queue[currentIndex]
      : null;

  StreamSubscription<PlayerState>? _stateSub;

  void init() {
    _stateSub = player.playerStateStream.listen((state) {
      if (state.processingState == ProcessingState.completed) {
        _onCompleted();
      }
      notifyListeners();
    });
  }

  Future<void> playQueue(List<Track> tracks, int index) async {
    queue = List.of(tracks);
    await _playAt(index);
  }

  Future<void> _playAt(int index) async {
    if (index < 0 || index >= queue.length) return;
    currentIndex = index;
    final generation = ++_playGeneration;
    final track = queue[index];
    loading = true;
    error = null;
    notifyListeners();
    try {
      final link = await _source.streamLink(track.fileId);
      if (generation != _playGeneration) return; // 已被更新的点播取代
      await player.setAudioSource(
        AudioSource.uri(Uri.parse(link.url), headers: link.headers),
      );
      onTrackChanged?.call(track);
      await player.play();
    } catch (e) {
      if (generation == _playGeneration) error = e.toString();
    } finally {
      if (generation == _playGeneration) {
        loading = false;
        notifyListeners();
      }
    }
  }

  Future<void> toggle() async {
    if (player.playing) {
      await player.pause();
    } else {
      await player.play();
    }
    notifyListeners();
  }

  Future<void> next() async {
    if (queue.isEmpty) return;
    var idx = (currentIndex + 1) % queue.length;
    if (mode == PlayMode.shuffle && queue.length > 1) {
      do {
        idx = _random.nextInt(queue.length);
      } while (idx == currentIndex);
    }
    await _playAt(idx);
  }

  Future<void> previous() async {
    if (queue.isEmpty) return;
    // 播放超过 3 秒时先回到本曲开头（主流播放器行为）。
    if (player.position > const Duration(seconds: 3)) {
      await player.seek(Duration.zero);
      return;
    }
    final idx = (currentIndex - 1 + queue.length) % queue.length;
    await _playAt(idx);
  }

  Future<void> _onCompleted() async {
    if (mode == PlayMode.repeatOne && current != null) {
      await player.seek(Duration.zero);
      await player.play();
      return;
    }
    if (mode == PlayMode.sequence && currentIndex >= queue.length - 1) {
      await player.pause();
      await player.seek(Duration.zero);
      notifyListeners();
      return;
    }
    await next();
  }

  void setMode(PlayMode m) {
    mode = m;
    onModeChanged?.call(m);
    notifyListeners();
  }

  /// 跳到队列中指定一首（队列列表点选）。
  Future<void> playAtIndex(int index) => _playAt(index);

  @override
  void dispose() {
    _stateSub?.cancel();
    player.dispose();
    super.dispose();
  }
}
