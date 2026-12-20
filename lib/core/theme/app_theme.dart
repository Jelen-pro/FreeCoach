import 'package:material_ui/material_ui.dart';

const _background = Color(0xFF101211);
const _surface = Color(0xFF1B211E);
const _accent = Color(0xFFB8F36B);

final appTheme = ThemeData(
  colorScheme:
      ColorScheme.fromSeed(
        seedColor: _accent,
        brightness: Brightness.dark,
      ).copyWith(
        primary: _accent,
        onPrimary: _background,
        surface: _background,
        surfaceContainer: _surface,
        onSurface: Colors.white,
        onSurfaceVariant: const Color(0xFFA7B0A9),
        error: const Color(0xFFFF6262),
      ),
  scaffoldBackgroundColor: _background,
  cardTheme: CardThemeData(
    color: _surface,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
  ),
);
