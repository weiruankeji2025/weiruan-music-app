import 'package:flutter_test/flutter_test.dart';
import 'package:weiruan_music/core/filename_parser.dart';

void main() {
  group('parseFileName', () {
    test('歌手 - 歌名', () {
      final r = parseFileName('周杰伦 - 晴天.flac');
      expect(r.artist, '周杰伦');
      expect(r.title, '晴天');
    });
    test('带音轨号', () {
      final r = parseFileName('01. 林俊杰 - 江南.mp3');
      expect(r.artist, '林俊杰');
      expect(r.title, '江南');
    });
    test('只有歌名', () {
      final r = parseFileName('晴天.flac');
      expect(r.artist, '未知歌手');
      expect(r.title, '晴天');
    });
    test('尾部音质标注去掉', () {
      final r = parseFileName('邓紫棋 - 光年之外 [FLAC].flac');
      expect(r.title, '光年之外');
    });
    test('歌名里带连字符保留', () {
      final r = parseFileName('Aimer - Brave Shine -live-.mp3');
      expect(r.artist, 'Aimer');
      expect(r.title, 'Brave Shine -live-');
    });
  });

  group('isAudioFile', () {
    test('常见格式', () {
      for (final n in ['a.mp3', 'b.FLAC', 'c.m4a', 'd.opus', 'e.ape']) {
        expect(isAudioFile(n), isTrue, reason: n);
      }
    });
    test('非音频', () {
      for (final n in ['a.lrc', 'b.jpg', 'c', 'd.mp4']) {
        expect(isAudioFile(n), isFalse, reason: n);
      }
    });
  });
}
