import 'package:material_ui/material_ui.dart';

abstract final class AppColors {
  static const Color navy = Color(0xFF1B2B4B);
  static const Color gold = Color(0xFFC4932A);
  static const Color cream = Color(0xFFF7F3EC);
  static const Color border = Color(0xFFE3DDD2);
  static const Color muted = Color(0xFF6B6459);
  static const Color success = Color(0xFF0B7A55);
  static const Color info = Color(0xFF1D4ED8);
  static const Color danger = Color(0xFFB3261E);
}

const TextStyle headingStyle = TextStyle(
  fontFamily: 'PlayfairDisplay',
  package: 'bookborrow_shared',
  fontWeight: FontWeight.w700,
  fontVariations: [FontVariation('wght', 700)],
);

ThemeData buildAppTheme() {
  final ColorScheme colors = ColorScheme.fromSeed(
    seedColor: AppColors.navy,
    primary: AppColors.navy,
    secondary: AppColors.gold,
    surface: Colors.white,
    error: AppColors.danger,
  );
  final RoundedRectangleBorder shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(10));

  return ThemeData(
    colorScheme: colors,
    scaffoldBackgroundColor: AppColors.cream,
    textTheme: TextTheme(
      headlineMedium: headingStyle.copyWith(fontSize: 28, color: AppColors.navy),
      titleLarge: headingStyle.copyWith(fontSize: 22, color: AppColors.navy),
    ),
    appBarTheme: AppBarThemeData(
      backgroundColor: AppColors.navy,
      foregroundColor: Colors.white,
      titleTextStyle: headingStyle.copyWith(fontSize: 22, color: Colors.white),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      shape: shape.copyWith(side: const BorderSide(color: AppColors.border)),
    ),
    filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(shape: shape)),
    outlinedButtonTheme: OutlinedButtonThemeData(style: OutlinedButton.styleFrom(shape: shape)),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: Colors.white,
      errorMaxLines: 3,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.border),
      ),
    ),
  );
}
