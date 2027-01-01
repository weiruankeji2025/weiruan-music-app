/// 安卓后台播放 + 锁屏/通知栏控制（audio_service）。
/// Windows 上 audio_service 不提供通知栏，初始化失败时静默降级，
/// 播放本身不受影响。
library;

import 'package:audio_service/audio_service.dart';
import 'package:just_audio/just_audio.dart';

import '../core/models.dart';
import 'player_controller.dart';

class MusicAudioHandler extends BaseAudioHandler with SeekHandler {
  MusicAudioHandler(this._controller) {
    _controller.player.playbackEventStream.listen(_broadcast);
    _controller.onTrackChanged = _setMediaItem;
  }
  final PlayerController _controller;

  void _setMediaItem(Track? track) {
    if (track == null) return;
    mediaItem.add(
      MediaItem(
        id: track.key,
        title: track.title,
        artist: track.artist,
        album: track.album.isEmpty ? '威软音乐' : track.album,
      ),
    );
  }

  void _broadcast(PlaybackEvent event) {
    final player = _controller.player;
    playbackState.add(
      playbackState.value.copyWith(
        controls: [
          MediaControl.skipToPrevious,
          if (player.playing) MediaControl.pause else MediaControl.play,
          MediaControl.stop,
          MediaControl.skipToNext,
        ],
        systemActions: const {
          MediaAction.seek,
          MediaAction.seekForward,
          MediaAction.seekBackward,
        },
        androidCompactActionIndices: const [0, 1, 3],
        processingState: switch (player.processingState) {
          ProcessingState.idle => AudioProcessingState.idle,
          ProcessingState.loading => AudioProcessingState.loading,
          ProcessingState.buffering => AudioProcessingState.buffering,
          ProcessingState.ready => AudioProcessingState.ready,
          ProcessingState.completed => AudioProcessingState.completed,
        },
        playing: player.playing,
        updatePosition: player.position,
        bufferedPosition: player.bufferedPosition,
        speed: player.speed,
        queueIndex: _controller.currentIndex,
      ),
    );
  }

  @override
  Future<void> play() => _controller.player.play();
  @override
  Future<void> pause() => _controller.player.pause();
  @override
  Future<void> seek(Duration position) => _controller.player.seek(position);
  @override
  Future<void> skipToNext() => _controller.next();
  @override
  Future<void> skipToPrevious() => _controller.previous();
  @override
  Future<void> stop() async {
    await _controller.player.stop();
    await super.stop();
  }
}

Future<void> initAudioService(PlayerController controller) async {
  try {
    await AudioService.init(
      builder: () => MusicAudioHandler(controller),
      config: const AudioServiceConfig(
        androidNotificationChannelId: 'org.weiruan.music.channel.audio',
        androidNotificationChannelName: '威软音乐播放',
        androidNotificationOngoing: true,
        androidStopForegroundOnPause: true,
      ),
    );
  } catch (_) {
    // Windows 等平台无通知栏实现，降级为普通播放。
  }
}
