/// LRC 歌词解析（纯逻辑）。
library;

class LyricLine {
  const LyricLine(this.time, this.text);
  final Duration time;
  final String text;
}

List<LyricLine> parseLrc(String content) {
  final lines = <LyricLine>[];
  final tag = RegExp(r'\[(\d{1,3}):(\d{1,2})(?:[.:](\d{1,3}))?\]');
  for (final raw in content.split(RegExp(r'\r?\n'))) {
    final matches = tag.allMatches(raw).toList();
    if (matches.isEmpty) continue;
    final text = raw.replaceAll(tag, '').trim();
    for (final m in matches) {
      final min = int.parse(m.group(1)!);
      final sec = int.parse(m.group(2)!);
      var ms = 0;
      final frac = m.group(3);
      if (frac != null) {
        ms = int.parse(frac.padRight(3, '0').substring(0, 3));
      }
      lines.add(
        LyricLine(Duration(minutes: min, seconds: sec, milliseconds: ms), text),
      );
    }
  }
  lines.sort((a, b) => a.time.compareTo(b.time));
  return lines;
}

/// 当前播放位置对应的歌词行下标，-1 表示还没到第一行。
int currentLyricIndex(List<LyricLine> lines, Duration pos) {
  var idx = -1;
  for (var i = 0; i < lines.length; i++) {
    if (lines[i].time <= pos) {
      idx = i;
    } else {
      break;
    }
  }
  return idx;
}
