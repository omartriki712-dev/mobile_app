import 'package:material_ui/material_ui.dart';

class AppColors {
  // Authentication form colors
  static const Color accentBlue = Color(0xFF0B8DF1);
  static const Color inputGrey = Color(0xFFD9D9D9);
  static const Color inputText = Color(0xFF6F6F6F);

  // Brand forest greens
  static const Color ink = Color(0xFF253D38);
  static const Color primaryGreen = Color(0xFF2F5D50);
  static const Color darkGreen = Color(0xFF1E332E);
  static const Color hoverGreen = Color(0xFF264D42);
  static const Color sidebarBg = Color(0xFF223833);

  // Warm backgrounds & cards
  static const Color background = Color(0xFFF8F7F3);
  static const Color card = Color(0xFFFDFCFA);
  static const Color panelBg = Color(0xFFF3F1EA);
  static const Color line = Color(0xFFE6E3DA);
  static const Color borderSubtle = Color(0xFFD9D6CC);

  // Accent & functional colors
  static const Color gold = Color(0xFFE9A94B);
  static const Color red = Color(0xFFB03A2C);
  static const Color textMuted = Color(0xFF66736F);
  static const Color textSubtle = Color(0xFF9FB5AD);

  // Badge backgrounds and foregrounds
  static const Color badgePaidBg = Color(0xFFDCEBE4);
  static const Color badgePaidFg = Color(0xFF2F5D50);
  static const Color badgePartialBg = Color(0xFFF6E7C8);
  static const Color badgePartialFg = Color(0xFF9A6A12);
  static const Color badgeUnpaidBg = Color(0xFFF3D9D5);
  static const Color badgeUnpaidFg = Color(0xFFA03A2C);
}

class AppTheme {
  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primaryGreen,
        primary: AppColors.primaryGreen,
        secondary: AppColors.gold,
        surface: AppColors.card,
        error: AppColors.red,
      ),
      fontFamily: 'Roboto',
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.card,
        elevation: 0,
        iconTheme: IconThemeData(color: AppColors.ink),
        titleTextStyle: TextStyle(
          color: AppColors.ink,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          side: const BorderSide(color: AppColors.line),
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.card,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.borderSubtle),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.borderSubtle),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.primaryGreen, width: 1.5),
        ),
        labelStyle: const TextStyle(color: AppColors.textMuted, fontSize: 13),
        hintStyle: const TextStyle(color: AppColors.textSubtle, fontSize: 13),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryGreen,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.ink,
          side: const BorderSide(color: AppColors.line),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.line,
        thickness: 1,
        space: 1,
      ),
    );
  }
}
