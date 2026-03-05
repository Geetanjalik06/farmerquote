import 'package:flutter/material.dart';

class AppColors {
  static const primary = Color(0xFF1A3A2A);
  static const secondary = Color(0xFF2D6A4F);
  static const accent = Color(0xFF52B788);
  static const highlight = Color(0xFFF4A261);
  static const highlightDark = Color(0xFFE76F51);
  static const background = Color(0xFFFAF8F2);
  static const surface = Color(0xFFFFFFFF);
  static const greenPale = Color(0xFFD8F3DC);
  static const greenLight = Color(0xFF95D5B2);
  static const amberLight = Color(0xFFFFF7ED);
  static const textDark = Color(0xFF111827);
  static const textMid = Color(0xFF374151);
  static const textSoft = Color(0xFF6B7280);
  static const textFaint = Color(0xFF9CA3AF);
  static const divider = Color(0xFFE5E7EB);

  static const headerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF1A3A2A),
      Color(0xFF2D5A40),
    ],
  );

  static const splashGradient = LinearGradient(
    colors: [
      Color(0xFF0D2318),
      Color(0xFF2D6A4F),
      Color(0xFF52B788),
    ],
    stops: [0, 0.5, 1],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}

