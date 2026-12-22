import 'package:flutter/material.dart';

/// Palet Sleepy Ruben, diambil dari CSS web live (prithalize.my.id).
abstract final class AppColors {
  static const forest = Color(0xFF153A2B); // hijau tua, warna utama
  static const moss = Color(0xFF2F523E); // hijau sekunder
  static const sun = Color(0xFFFCC046); // kuning aksen
  static const clay = Color(0xFFCD692C); // oranye aksen
  static const ink = Color(0xFF1C2B22); // teks utama
  static const muted = Color(0xFF6B7280); // teks sekunder
  static const mist = Color(0xFFF4F8F8); // latar halaman
  static const mint = Color(0xFFEAF2EE); // latar lembut / pilihan
  static const line = Color(0xFFDCE7E8); // garis dan border
  static const danger = Color(0xFFB42318);
  static const dangerSoft = Color(0xFFFDECEA);
  static const white = Color(0xFFFFFFFF);
}

/// Font dibundle di assets/fonts supaya tampilan tetap sama saat offline.
abstract final class AppFonts {
  static const body = 'Poppins';
  static const brand = 'Pacifico'; // khusus logo/judul merek
}

abstract final class AppTheme {
  static const _radius = BorderRadius.all(Radius.circular(12));

  /// Gaya teks logo "photobooth-sleepy".
  static const brandTitle = TextStyle(
    fontFamily: AppFonts.brand,
    fontSize: 28,
    color: AppColors.forest,
  );

  static ThemeData light() {
    const scheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.forest,
      onPrimary: AppColors.white,
      primaryContainer: AppColors.mint,
      onPrimaryContainer: AppColors.forest,
      secondary: AppColors.moss,
      onSecondary: AppColors.white,
      secondaryContainer: AppColors.mint,
      onSecondaryContainer: AppColors.moss,
      tertiary: AppColors.sun,
      onTertiary: AppColors.ink,
      tertiaryContainer: Color(0xFFFFF8EC),
      onTertiaryContainer: Color(0xFF793100),
      error: AppColors.danger,
      onError: AppColors.white,
      errorContainer: AppColors.dangerSoft,
      onErrorContainer: AppColors.danger,
      surface: AppColors.white,
      onSurface: AppColors.ink,
      onSurfaceVariant: AppColors.muted,
      outline: AppColors.line,
      outlineVariant: AppColors.line,
    );

    const buttonShape = RoundedRectangleBorder(borderRadius: _radius);
    const buttonText = TextStyle(fontFamily: AppFonts.body, fontWeight: FontWeight.w600);
    const buttonSize = Size(64, 48);

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: AppFonts.body,
      scaffoldBackgroundColor: AppColors.mist,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.forest,
        elevation: 0,
        scrolledUnderElevation: 0,
        shape: Border(bottom: BorderSide(color: AppColors.line)),
        titleTextStyle: TextStyle(
          fontFamily: AppFonts.body,
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: AppColors.forest,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.forest,
          foregroundColor: AppColors.white,
          minimumSize: buttonSize,
          shape: buttonShape,
          textStyle: buttonText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.forest,
          side: const BorderSide(color: AppColors.forest),
          minimumSize: buttonSize,
          shape: buttonShape,
          textStyle: buttonText,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: AppColors.clay, textStyle: buttonText),
      ),
      cardTheme: const CardThemeData(
        color: AppColors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
          side: BorderSide(color: AppColors.line),
        ),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        filled: true,
        fillColor: AppColors.white,
        border: OutlineInputBorder(borderRadius: _radius, borderSide: BorderSide(color: AppColors.line)),
        enabledBorder: OutlineInputBorder(borderRadius: _radius, borderSide: BorderSide(color: AppColors.line)),
        focusedBorder: OutlineInputBorder(
          borderRadius: _radius,
          borderSide: BorderSide(color: AppColors.forest, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(borderRadius: _radius, borderSide: BorderSide(color: AppColors.danger)),
      ),
      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: AppColors.white,
        indicatorColor: AppColors.sun,
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.ink,
      ),
      dividerTheme: const DividerThemeData(color: AppColors.line),
    );
  }
}
