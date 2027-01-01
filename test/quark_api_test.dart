import 'package:flutter_test/flutter_test.dart';
import 'package:weiruan_music/sources/music_source.dart';
import 'package:weiruan_music/sources/quark/quark_api.dart';

void main() {
  group('parseListResponse（mock 数据，结构按 docs/QUARK_API.md）', () {
    test('解析文件列表', () {
      final entries = QuarkApi.parseListResponse(
        '{"status":200,"code":0,"message":"ok","data":{"list":['
        '{"fid":"abc","file_name":"我的音乐","dir":true,"size":0,"pdir_fid":"0","updated_at":1700000000000},'
        '{"fid":"def","file_name":"周杰伦 - 晴天.flac","dir":false,"size":31457280,"pdir_fid":"abc","updated_at":1700000001000}'
        ']}}',
      );
      expect(entries.length, 2);
      expect(entries.first.isDir, isTrue);
      expect(entries.last.name, '周杰伦 - 晴天.flac');
      expect(entries.last.size, 31457280);
    });

    test('登录失效抛 Auth 异常', () {
      expect(
        () => QuarkApi.parseListResponse(
          '{"status":401,"code":401,"message":"未登录"}',
        ),
        throwsA(isA<SourceAuthException>()),
      );
    });

    test('普通错误抛 SourceException', () {
      expect(
        () => QuarkApi.parseListResponse(
          '{"status":500,"code":500,"message":"服务器错误"}',
        ),
        throwsA(isA<SourceException>()),
      );
    });
  });

  group('parseDownloadUrl', () {
    test('取 data[0].download_url', () {
      final url = QuarkApi.parseDownloadUrl(
        '{"status":200,"code":0,"data":[{"download_url":"https://dl.example.com/x.flac"}]}',
      );
      expect(url, 'https://dl.example.com/x.flac');
    });
    test('无直链报错', () {
      expect(
        () => QuarkApi.parseDownloadUrl('{"status":200,"code":0,"data":[]}'),
        throwsA(isA<SourceException>()),
      );
    });
  });
}
