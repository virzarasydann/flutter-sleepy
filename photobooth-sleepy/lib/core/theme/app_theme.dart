import 'package:flutter/material.dart';

/// Warna dari web photobooth, sesuai Photobooth-Plan/03-spesifikasi-desain.md Bab 1.1.
/// Hex yang beda tipis sengaja dipisah supaya tidak ada nilai yang dibulatkan.
abstract final class AppColors {
  // Primer (hijau)
  static const moss = Color(0xFF2F523E); // warna utama area login
  static const forest = Color(0xFF153A2B); // hijau gelap halaman publik dan editor
  static const pine = Color(0xFF2F5440); // tombol outline, item menu publik aktif
  static const deep = Color(0xFF2D5141); // tombol dark, CTA
  static const mossDark = Color(0xFF183B28); // fokus input admin, judul galeri
  static const mossPressed = Color(0xFF244030); // tombol hijau saat ditekan
  static const mossHover = Color(0xFF244430);
  static const deepHover = Color(0xFF254436);
  static const forestPressed = Color(0xFF1B3124);
  static const mossInk = Color(0xFF486153); // ikon tombol bulat header

  // Aksen
  static const sun = Color(0xFFFCC046);
  static const sunHover = Color(0xFFF5B52F);
  static const authYellow = Color(0xFFFCC453);
  static const clay = Color(0xFFCD692C);
  static const clayPressed = Color(0xFFB85820);
  static const terracotta = Color(0xFFBE523C);
  static const rust = Color(0xFF7E3300);
  static const peach = Color(0xFFFFDBCB);
  static const peachInk = Color(0xFF5A2200);
  static const peachShadow = Color(0xFF793100);

  // Latar
  static const appBg = Color(0xFFF5F6F8); // latar area login
  static const publicBgTop = Color(0xFFE5EEEE); // gradient latar publik, atas
  static const galleryBg = Color(0xFFF7F8F6);
  static const mist = Color(0xFFF4F8F8); // tombol sekunder (softButtonBg)
  static const mintBg = Color(0xFFF3FAF6);
  static const creamBg = Color(0xFFFFF8EC);
  static const canvasBg = Color(0xFFFBF7EC);
  static const canvasDot = Color(0xFFD8D0B8);
  static const authTopBg = Color(0xFFCCCCCC);
  static const cameraErrBg = Color(0xFF111A15);
  static const footerBg = Color(0xFF153A2B);

  // Permukaan kartu
  static const white = Color(0xFFFFFFFF);
  static const softGreen = Color(0xFFE6F0EB);
  static const navActive = Color(0xFFD8E1E3);
  static const mint = Color(0xFFEAF2EE); // badgeGreen
  static const badgeVip = Color(0xFFFAF0E8);
  static const paleGray = Color(0xFFDCE7E8);
  static const slotPicked = Color(0xFFFFF3D6);
  static const galleryPill = Color(0xFFE6ECE8);

  // Teks
  static const ink = Color(0xFF1C2B22); // teks dasar area login
  static const bodyPublic = Color(0xFF212529);
  static const heroText = Color(0xFF111111);
  static const black = Color(0xFF000000);
  static const muted = Color(0xFF5B6B64);
  static const mutedWarm = Color(0xFF4D534F);
  static const mutedCard = Color(0xFF6B7280);
  static const gray600 = Color(0xFF4A5565);
  static const gray500 = Color(0xFF6A7282);
  static const gray400 = Color(0xFF99A1AF);
  static const textHasil = Color(0xFF4B5563);
  static const paketLabel = Color(0xFF7A8A82);
  static const placeholderAuth = Color(0xFF7A7A7A);

  // Border
  static const line = Color(0xFFDCE7E8); // garis area login
  static const lineSoft = Color(0xFFDCE8E2);
  static const linePublic = Color(0xFFE6F0EB);
  static const lineTable = Color(0xFFE5E7EB); // sama dengan gray-200
  static const tabBorder = Color(0xFFC3D3CB);
  static const hardBorder = Color(0xFF153A2B);

  // Sukses
  static const emerald500 = Color(0xFF00BC7D);
  static const emerald700 = Color(0xFF007A55);
  static const emerald50 = Color(0xFFECFDF5);
  static const emerald200 = Color(0xFFA4F4CF);
  static const green100 = Color(0xFFDCFCE7);
  static const green200 = Color(0xFFB9F8CF);
  static const green700 = Color(0xFF008236);
  static const authSuccess = Color(0xFFC8F0D4);

  // Peringatan
  static const amber300 = Color(0xFFFFD230);
  static const amber700 = Color(0xFFBB4D00);
  static const amber50 = Color(0xFFFFFBEB);
  static const amber500 = Color(0xFFFE9A00);
  static const authInfo = Color(0xFFFFF1C2);

  // Error
  static const danger = Color(0xFFB42318);
  static const dangerSoft = Color(0xFFFDECEA);
  static const red600 = Color(0xFFE7000B);
  static const red700 = Color(0xFFC10007);
  static const red50 = Color(0xFFFEF2F2);
  static const red200 = Color(0xFFFFC9C9);
  static const red100 = Color(0xFFFFE2E2);
  static const authErrBorder = Color(0xFF8B1E0F);
  static const deleteDark = Color(0xFF3A2526);

  // Overlay
  static const scrim50 = Color(0x80000000); // hitam 50%
  static const scrim60 = Color(0x99000000);
  static const scrim40 = Color(0x66000000);
  static const scrim80 = Color(0xCC000000);
  static const scrimForest50 = Color(0x80153A2B);
  static const flash = Color(0xF2FFFFFF);
}

/// Latar gradient halaman publik (`publicBg`).
abstract final class AppGradients {
  static const publicBg = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [AppColors.publicBgTop, AppColors.white],
  );
}

/// Font khusus. Teks lain memakai font sistem seperti web (`font-sans`).
abstract final class AppFonts {
  static const brand = 'Pacifico'; // kata sorot halaman login dan daftar
}

/// Gaya teks khusus dari Bab 1.2 yang tidak masuk slot TextTheme.
abstract final class AppTextStyles {
  static const brandName = TextStyle(
    fontSize: 18.4,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.184,
    color: AppColors.forest,
  );
  static const brandNameSm = TextStyle(
    fontSize: 16.8,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.168,
    color: AppColors.forest,
  );
  static const brandSub = TextStyle(
    fontSize: 15.2,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.152,
    color: AppColors.moss,
  );
  static const heroTitle = TextStyle(
    fontSize: 38.4,
    fontWeight: FontWeight.w800,
    height: 1.06,
    letterSpacing: -0.768,
    color: AppColors.forest,
  );
  static const pageTitlePublic = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.w800,
    height: 1.1,
    color: AppColors.forest,
  );
  static const sectionTitle = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w800,
    height: 1.15,
    color: AppColors.forest,
  );
  static const eyebrow = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    height: 16 / 12,
    letterSpacing: 1.8,
    color: AppColors.rust,
  );
  static const buttonMd = TextStyle(fontSize: 15.2, fontWeight: FontWeight.w500);
  static const buttonSm = TextStyle(fontSize: 14, fontWeight: FontWeight.w500);
  static const buttonApp = TextStyle(fontSize: 12, fontWeight: FontWeight.w700, height: 16 / 12);
  static const sidebarItem = TextStyle(fontSize: 12, fontWeight: FontWeight.w600, height: 16 / 12);
  static const sidebarSection = TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.5,
    color: AppColors.gray400,
  );
  static const badge = TextStyle(fontSize: 10, fontWeight: FontWeight.w700);
  static const navLabelMobile = TextStyle(
    fontSize: 10.88,
    fontWeight: FontWeight.w500,
    color: AppColors.forest,
  );
  static const menuMobileItem = TextStyle(fontSize: 15.2, color: AppColors.forest);
  static const caption = TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.gray600);
  static const helper = TextStyle(fontSize: 10, color: AppColors.gray500);
  static const countdown = TextStyle(
    fontSize: 72,
    fontWeight: FontWeight.w900,
    height: 1,
    color: AppColors.white,
  );
}

/// Shadow dari Bab 1.3 (x, y, blur, spread, warna).
abstract final class AppShadows {
  static const shadow2xs = [BoxShadow(color: Color(0x0D000000), offset: Offset(0, 1))];
  static const shadowXs = [BoxShadow(color: Color(0x0D000000), offset: Offset(0, 1), blurRadius: 2)];
  static const shadowSm = [
    BoxShadow(color: Color(0x1A000000), offset: Offset(0, 1), blurRadius: 3),
    BoxShadow(color: Color(0x1A000000), offset: Offset(0, 1), blurRadius: 2, spreadRadius: -1),
  ];
  static const shadowMd = [
    BoxShadow(color: Color(0x1A000000), offset: Offset(0, 4), blurRadius: 6, spreadRadius: -1),
    BoxShadow(color: Color(0x1A000000), offset: Offset(0, 2), blurRadius: 4, spreadRadius: -2),
  ];
  static const shadowLg = [
    BoxShadow(color: Color(0x1A000000), offset: Offset(0, 10), blurRadius: 15, spreadRadius: -3),
    BoxShadow(color: Color(0x1A000000), offset: Offset(0, 4), blurRadius: 6, spreadRadius: -4),
  ];
  static const shadowXl = [
    BoxShadow(color: Color(0x1A000000), offset: Offset(0, 20), blurRadius: 25, spreadRadius: -5),
    BoxShadow(color: Color(0x1A000000), offset: Offset(0, 8), blurRadius: 10, spreadRadius: -6),
  ];
  static const shadow2xl = [BoxShadow(color: Color(0x40000000), offset: Offset(0, 25), blurRadius: 50, spreadRadius: -12)];
  static const drawer = [BoxShadow(color: Color(0x2E000000), blurRadius: 24)];
  static const primaryHard = [BoxShadow(color: AppColors.peachShadow, offset: Offset(0, 4))];
  static const primaryHardPressed = [BoxShadow(color: AppColors.peachShadow, offset: Offset(0, 2))];
  static const hardCard = [BoxShadow(color: AppColors.hardBorder, offset: Offset(5, 5))];
  static const hardEditor = [BoxShadow(color: AppColors.hardBorder, offset: Offset(4, 4))];
  static const authButton = [BoxShadow(color: Color(0x33000000), offset: Offset(0, 4), blurRadius: 10)];
  static const paketCard = [BoxShadow(color: Color(0x14153A2B), offset: Offset(0, 6), blurRadius: 18)];
  static const galeriCard = [BoxShadow(color: Color(0x0A153A2B), offset: Offset(0, 2), blurRadius: 10)];
  static const stackCard = [BoxShadow(color: Color(0x1F000000), offset: Offset(0, 6), blurRadius: 14)];
  static const figure = [BoxShadow(color: Color(0x26153A2B), offset: Offset(0, 10), blurRadius: 24)];
  static const canvasPaper = [BoxShadow(color: Color(0x40153A2B), offset: Offset(0, 4), blurRadius: 16)];
}

/// Easing bawaan Tailwind (`cubic-bezier(.4,0,.2,1)`), dipakai transisi web.
const webEase = Cubic(0.4, 0, 0.2, 1);

abstract final class AppTheme {
  /// Gaya teks merek lama untuk splash dan halaman yang belum dirombak.
  static const brandTitle = TextStyle(
    fontFamily: AppFonts.brand,
    fontSize: 28,
    color: AppColors.forest,
  );

  static ThemeData light() {
    const scheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.moss,
      onPrimary: AppColors.white,
      primaryContainer: AppColors.mint,
      onPrimaryContainer: AppColors.moss,
      secondary: AppColors.forest,
      onSecondary: AppColors.white,
      secondaryContainer: AppColors.softGreen,
      onSecondaryContainer: AppColors.forest,
      tertiary: AppColors.clay,
      onTertiary: AppColors.white,
      tertiaryContainer: AppColors.badgeVip,
      onTertiaryContainer: AppColors.clay,
      error: AppColors.danger,
      onError: AppColors.white,
      errorContainer: AppColors.dangerSoft,
      onErrorContainer: AppColors.danger,
      surface: AppColors.white,
      onSurface: AppColors.ink,
      onSurfaceVariant: AppColors.gray500,
      outline: AppColors.line,
      outlineVariant: AppColors.lineSoft,
      scrim: AppColors.black,
      shadow: AppColors.black,
    );

    const noOverlay = WidgetStatePropertyAll<Color>(Colors.transparent);
    const radius16 = BorderRadius.all(Radius.circular(16));

    // Tombol hijau area login (Bab 1.6 dan 2.1.b).
    final greenButton = ButtonStyle(
      backgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) return AppColors.gray400.withValues(alpha: 0.75);
        if (states.contains(WidgetState.pressed)) return AppColors.mossPressed;
        return AppColors.moss;
      }),
      foregroundColor: const WidgetStatePropertyAll(AppColors.white),
      iconColor: const WidgetStatePropertyAll(AppColors.white),
      overlayColor: noOverlay,
      elevation: const WidgetStatePropertyAll(0),
      minimumSize: const WidgetStatePropertyAll(Size(64, 42)),
      padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 16, vertical: 10)),
      shape: const WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
      ),
      textStyle: const WidgetStatePropertyAll(AppTextStyles.buttonApp),
      splashFactory: NoSplash.splashFactory,
    );

    const adminBorder = OutlineInputBorder(
      borderRadius: radius16,
      borderSide: BorderSide(color: AppColors.moss, width: 2),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      // Web tidak punya ripple dan efek hover di ponsel.
      splashFactory: NoSplash.splashFactory,
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      hoverColor: Colors.transparent,
      scaffoldBackgroundColor: AppColors.appBg,
      dividerColor: AppColors.line,
      textTheme: _textTheme(),
      // Web tidak punya animasi antar halaman.
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: _NoTransitionBuilder(),
          TargetPlatform.iOS: _NoTransitionBuilder(),
          TargetPlatform.linux: _NoTransitionBuilder(),
          TargetPlatform.macOS: _NoTransitionBuilder(),
          TargetPlatform.windows: _NoTransitionBuilder(),
          TargetPlatform.fuchsia: _NoTransitionBuilder(),
        },
      ),
      // AppBar masih dipakai layar yang belum dirombak (tahap B-D).
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.moss,
        elevation: 0,
        scrolledUnderElevation: 0,
        shape: Border(bottom: BorderSide(color: AppColors.line)),
        titleTextStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.moss),
      ),
      filledButtonTheme: FilledButtonThemeData(style: greenButton),
      elevatedButtonTheme: ElevatedButtonThemeData(style: greenButton),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: ButtonStyle(
          foregroundColor: const WidgetStatePropertyAll(AppColors.pine),
          iconColor: const WidgetStatePropertyAll(AppColors.pine),
          overlayColor: noOverlay,
          side: const WidgetStatePropertyAll(BorderSide(color: AppColors.pine, width: 2)),
          shape: const WidgetStatePropertyAll(StadiumBorder()),
          minimumSize: const WidgetStatePropertyAll(Size(100, 50)),
          padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 20)),
          textStyle: const WidgetStatePropertyAll(AppTextStyles.buttonMd),
          splashFactory: NoSplash.splashFactory,
        ),
      ),
      textButtonTheme: const TextButtonThemeData(
        style: ButtonStyle(
          foregroundColor: WidgetStatePropertyAll(AppColors.moss),
          overlayColor: noOverlay,
          padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 8, vertical: 8)),
          textStyle: WidgetStatePropertyAll(TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
          splashFactory: NoSplash.splashFactory,
        ),
      ),
      iconButtonTheme: const IconButtonThemeData(
        style: ButtonStyle(overlayColor: noOverlay, splashFactory: NoSplash.splashFactory),
      ),
      cardTheme: const CardThemeData(
        color: AppColors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: radius16,
          side: BorderSide(color: AppColors.lineSoft),
        ),
      ),
      // Input admin (Bab 2.3): border hijau 2 px, radius 16, tinggi minimum 52.
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: WidgetStateColor.resolveWith(
          (states) => states.contains(WidgetState.disabled) ? const Color(0xFFF3F4F6) : AppColors.white,
        ),
        contentPadding: const EdgeInsets.all(8),
        constraints: const BoxConstraints(minHeight: 52),
        border: adminBorder,
        enabledBorder: adminBorder,
        disabledBorder: adminBorder,
        focusedBorder: const OutlineInputBorder(
          borderRadius: radius16,
          borderSide: BorderSide(color: AppColors.mossDark, width: 2),
        ),
        errorBorder: const OutlineInputBorder(
          borderRadius: radius16,
          borderSide: BorderSide(color: AppColors.danger, width: 2),
        ),
        focusedErrorBorder: const OutlineInputBorder(
          borderRadius: radius16,
          borderSide: BorderSide(color: AppColors.danger, width: 2),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.ink,
      ),
      dividerTheme: const DividerThemeData(color: AppColors.line),
    );
  }

  // Ukuran / tebal / line-height dari Bab 1.6, warna dasar ink, tanpa letter-spacing bawaan M3.
  static TextTheme _textTheme() {
    TextStyle style(double size, FontWeight weight, double lineHeight, {double spacing = 0}) {
      return TextStyle(
        fontSize: size,
        fontWeight: weight,
        height: lineHeight / size,
        letterSpacing: spacing,
        color: AppColors.ink,
      );
    }

    return TextTheme(
      displaySmall: style(38.4, FontWeight.w800, 40.7, spacing: -0.77),
      headlineMedium: style(32, FontWeight.w800, 35.2),
      headlineSmall: style(30, FontWeight.w700, 36),
      titleLarge: style(24, FontWeight.w700, 32),
      titleMedium: style(16, FontWeight.w700, 24),
      titleSmall: style(14, FontWeight.w700, 20),
      bodyLarge: style(16, FontWeight.w400, 24),
      bodyMedium: style(14, FontWeight.w400, 20),
      bodySmall: style(12, FontWeight.w400, 16),
      labelLarge: style(14, FontWeight.w600, 20),
      labelMedium: style(12, FontWeight.w600, 16),
      labelSmall: style(10, FontWeight.w700, 15),
    );
  }
}

/// Pindah halaman tanpa animasi, sama dengan web.
class _NoTransitionBuilder extends PageTransitionsBuilder {
  const _NoTransitionBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return child;
  }
}
