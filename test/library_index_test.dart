import 'package:flutter_test/flutter_test.dart';
import 'package:weiruan_music/core/library_index.dart';
import 'package:weiruan_music/core/models.dart';

CloudEntry file(String id, String name) =>
    CloudEntry(id: id, name: name, isDir: false, size: 1000);

void main() {
  test('只留音频、去重、匹配同目录歌词、排序', () {
    final tracks = buildLibrary('quark', [
      ScannedFile(file('1', '周杰伦 - 晴天.flac'), '音乐'),
      ScannedFile(file('2', '周杰伦 - 晴天.lrc'), '音乐'),
      ScannedFile(file('3', 'cover.jpg'), '音乐'),
      ScannedFile(file('1', '周杰伦 - 晴天.flac'), '音乐'), // 重复 fid
      ScannedFile(file('4', 'Aimer - Brave Shine.mp3'), '音乐/日语'),
      ScannedFile(file('5', 'Aimer - Brave Shine.lrc'), '音乐'), // 不同目录不匹配
    ]);
    expect(tracks.length, 2);
    expect(tracks.first.artist, 'Aimer'); // 排序在前
    expect(tracks.first.lyricFileId, isNull);
    expect(tracks.last.title, '晴天');
    expect(tracks.last.lyricFileId, '2');
    expect(tracks.last.album, '音乐'); // 专辑取所在文件夹名
  });

  test('搜索按歌名/歌手', () {
    final tracks = buildLibrary('quark', [
      ScannedFile(file('1', '周杰伦 - 晴天.flac'), '音乐'),
      ScannedFile(file('2', '林俊杰 - 江南.mp3'), '音乐'),
    ]);
    expect(searchTracks(tracks, '晴天').length, 1);
    expect(searchTracks(tracks, '林俊杰').length, 1);
    expect(searchTracks(tracks, '').length, 2);
    expect(searchTracks(tracks, '不存在').length, 0);
  });
}
