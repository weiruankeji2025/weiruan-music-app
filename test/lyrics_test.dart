import 'package:flutter_test/flutter_test.dart';
import 'package:weiruan_music/core/lyrics.dart';

void main() {
  test('解析 LRC 时间轴（含多时间标签）', () {
    final lines = parseLrc(
      '[ti:晴天]\n[00:01.50]故事的小黄花\n[00:05.00][01:05.00]从出生那年就飘着',
    );
    expect(lines.length, 3);
    expect(lines[0].time, const Duration(seconds: 1, milliseconds: 500));
    expect(lines[0].text, '故事的小黄花');
    expect(lines[2].time, const Duration(minutes: 1, seconds: 5));
  });

  test('当前行定位', () {
    final lines = parseLrc('[00:01.00]a\n[00:03.00]b\n[00:05.00]c');
    expect(currentLyricIndex(lines, Duration.zero), -1);
    expect(currentLyricIndex(lines, const Duration(seconds: 3)), 1);
    expect(currentLyricIndex(lines, const Duration(seconds: 99)), 2);
  });
}
