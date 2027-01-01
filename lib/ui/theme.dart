/// 威软音乐主题：黑白双模式（用户 2027-01-01 要求），
/// 按 design/ 效果图：深色底 #0D1017、浅色底 #F7F8FA、红色 #E52D37。
library;

import 'package:flutter/material.dart';

const brandRed = Color(0xFFE52D37);
const darkBg = Color(0xFF0D1017);
const lightBg = Color(0xFFF7F8FA);

ThemeData musicDarkTheme() => _theme(Brightness.dark, darkBg);
ThemeData musicLightTheme() => _theme(Brightness.light, lightBg);

ThemeData _theme(Brightness brightness, Color bg) {
  final scheme = ColorScheme.fromSeed(
    seedColor: brandRed,
    brightness: brightness,
  ).copyWith(surface: bg);
  final isDark = brightness == Brightness.dark;
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: bg,
    appBarTheme: AppBarTheme(
      backgroundColor: bg,
      foregroundColor: isDark ? Colors.white : const Color(0xFF14181F),
      elevation: 0,
    ),
    sliderTheme: const SliderThemeData(
      activeTrackColor: brandRed,
      thumbColor: brandRed,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(backgroundColor: brandRed),
    ),
  );
}

/// 封面占位：按歌手名生成稳定配色渐变 + 歌名首字（效果图版式）。
/// v0.2 计划读内嵌封面/同目录 cover.jpg 后替换。
class CoverPlaceholder extends StatelessWidget {
  const CoverPlaceholder({
    super.key,
    required this.seed,
    this.label = '',
    this.size = 48,
  });
  final String seed;
  final String label;
  final double size;

  @override
  Widget build(BuildContext context) {
    final hue = (seed.hashCode.abs() % 360).toDouble();
    final c1 = HSLColor.fromAHSL(1, hue, 0.5, 0.42).toColor();
    final c2 = HSLColor.fromAHSL(1, (hue + 40) % 360, 0.55, 0.3).toColor();
    final ch = label.isNotEmpty ? String.fromCharCode(label.runes.first) : '♪';
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.16),
        gradient: LinearGradient(
          colors: [c1, c2],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Text(
        ch,
        style: TextStyle(
          color: Colors.white,
          fontSize: size * 0.42,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
