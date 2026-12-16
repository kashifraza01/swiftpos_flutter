import 'package:material_ui/material_ui.dart';

class PosTheme {
  static const Color canvas = Color(0xFFF1F5F9);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color slateDark = Color(0xFF0F172A);
  static const Color emerald = Color(0xFF059669);
  static const Color indigo = Color(0xFF4F46E5);
  static const Color amber = Color(0xFFD97706);
  static const Color crimson = Color(0xFFDC2626);
  static const Color border = Color(0xFFE2E8F0);

  static ThemeData get lightTheme {
    return ThemeData(
      brightness: Brightness.light,
      scaffoldBackgroundColor: canvas,
      colorScheme: ColorScheme.fromSeed(
        seedColor: indigo,
        primary: indigo,
        secondary: emerald,
        surface: surface,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: surface,
        foregroundColor: slateDark,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        titleTextStyle: TextStyle(
          color: slateDark,
          fontSize: 19,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.3,
        ),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: border),
        ),
      ),
      useMaterial3: true,
    );
  }
}
