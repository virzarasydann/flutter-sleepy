import 'package:flutter/material.dart';

abstract final class AppColors {
  static const moss = Color(0xFF2F523E);
  static const mossBright = Color(0xFF3E7856);
  static const mossTint = Color(0xFFE7F3EC);
  static const forest = Color(0xFF153A2B);
  static const pine = Color(0xFF2F5440);
  static const deep = Color(0xFF2D5141);
  static const mossDark = Color(0xFF183B28);
  static const mossPressed = Color(0xFF244030);
  static const mossHover = Color(0xFF244430);
  static const deepHover = Color(0xFF254436);
  static const forestPressed = Color(0xFF1B3124);
  static const mossInk = Color(0xFF486153);

  static const sun = Color(0xFFFCC046);
  static const sunHover = Color(0xFFF5B52F);
  static const authYellow = Color(0xFFFCC453);
  static const clay = Color(0xFFBE523C);
  static const clayPressed = Color(0xFFA24330);
  static const terracotta = Color(0xFFBE523C);
  static const rust = Color(0xFF7E3300);
  static const peach = Color(0xFFFFDBCB);
  static const peachInk = Color(0xFF5A2200);
  static const peachShadow = Color(0xFF793100);

  static const appBg = Color(0xFFFFFFFF);
  static const surfaceSoft = Color(0xFFF7FAFA);
  static const publicBgTop = Color(0xFFE5EEEE);
  static const galleryBg = Color(0xFFFFFFFF);
  static const mist = Color(0xFFF4F8F8);
  static const mintBg = Color(0xFFF3FAF6);
  static const creamBg = Color(0xFFFFF8EC);
  static const canvasBg = Color(0xFFFBF7EC);
  static const canvasDot = Color(0xFFD8D0B8);
  static const authTopBg = Color(0xFFCCCCCC);
  static const cameraErrBg = Color(0xFF111A15);
  static const footerBg = Color(0xFF153A2B);

  static const white = Color(0xFFFFFFFF);
  static const softGreen = Color(0xFFE6F0EB);
  static const navActive = Color(0xFFD8E1E3);
  static const mint = Color(0xFFEAF2EE);
  static const badgeVip = Color(0xFFFAF0E8);
  static const paleGray = Color(0xFFDCE7E8);
  static const slotPicked = Color(0xFFFFF3D6);
  static const galleryPill = Color(0xFFE6ECE8);

  static const ink = Color(0xFF1C2B22);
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

  static const line = Color(0xFFDCE7E8);
  static const lineSoft = Color(0xFFDCE8E2);
  static const linePublic = Color(0xFFE6F0EB);
  static const lineTable = Color(0xFFE5E7EB);
  static const tabBorder = Color(0xFFC3D3CB);
  static const hardBorder = Color(0xFF153A2B);

  static const emerald500 = Color(0xFF00BC7D);
  static const emerald700 = Color(0xFF007A55);
  static const emerald50 = Color(0xFFECFDF5);
  static const emerald200 = Color(0xFFA4F4CF);
  static const green100 = Color(0xFFDCFCE7);
  static const green200 = Color(0xFFB9F8CF);
  static const green700 = Color(0xFF008236);
  static const authSuccess = Color(0xFFC8F0D4);

  static const amber300 = Color(0xFFFFD230);
  static const amber700 = Color(0xFFBB4D00);
  static const amber50 = Color(0xFFFFFBEB);
  static const amber500 = Color(0xFFFE9A00);
  static const authInfo = Color(0xFFFFF1C2);

  static const danger = Color(0xFFB42318);
  static const dangerSoft = Color(0xFFFDECEA);
  static const red600 = Color(0xFFE7000B);
  static const red700 = Color(0xFFC10007);
  static const red50 = Color(0xFFFEF2F2);
  static const red200 = Color(0xFFFFC9C9);
  static const red100 = Color(0xFFFFE2E2);
  static const authErrBorder = Color(0xFF8B1E0F);
  static const deleteDark = Color(0xFF3A2526);

  static const scrim50 = Color(0x80000000);
  static const scrim60 = Color(0x99000000);
  static const scrim40 = Color(0x66000000);
  static const scrim80 = Color(0xCC000000);
  static const scrimForest50 = Color(0x80153A2B);
  static const flash = Color(0xF2FFFFFF);
}

abstract final class AppGradients {
  static const publicBg = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [AppColors.publicBgTop, AppColors.white],
  );
}

abstract final class AppFonts {
  static const brand = 'Pacifico';
}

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
  static const softCard = [
    BoxShadow(color: Color(0x14153A2B), offset: Offset(0, 6), blurRadius: 20),
    BoxShadow(color: Color(0x08000000), offset: Offset(0, 2), blurRadius: 6),
  ];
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

const webEase = Cubic(0.4, 0, 0.2, 1);

abstract final class AppTheme {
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
      tertiary: AppColors.sun,
      onTertiary: AppColors.ink,
      tertiaryContainer: AppColors.creamBg,
      onTertiaryContainer: AppColors.ink,
      error: AppColors.terracotta,
      onError: AppColors.white,
      errorContainer: AppColors.dangerSoft,
      onErrorContainer: AppColors.terracotta,
      surface: AppColors.white,
      onSurface: AppColors.ink,
      onSurfaceVariant: AppColors.muted,
      outline: AppColors.line,
      outlineVariant: AppColors.line,
      scrim: AppColors.black,
      shadow: AppColors.black,
    );

    const radius14 = BorderRadius.all(Radius.circular(14));
    const radius16 = BorderRadius.all(Radius.circular(16));

    final greenButton = ButtonStyle(
      backgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) return AppColors.line;
        if (states.contains(WidgetState.pressed)) return AppColors.mossPressed;
        return AppColors.moss;
      }),
      foregroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.disabled) ? AppColors.muted : AppColors.white,
      ),
      iconColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.disabled) ? AppColors.muted : AppColors.white,
      ),
      elevation: const WidgetStatePropertyAll(0),
      minimumSize: const WidgetStatePropertyAll(Size(64, 48)),
      padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 18, vertical: 12)),
      shape: const WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: radius14)),
      textStyle: const WidgetStatePropertyAll(TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
    );

    const adminBorder = OutlineInputBorder(
      borderRadius: radius16,
      borderSide: BorderSide(color: AppColors.line, width: 1.5),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      splashFactory: InkSparkle.splashFactory,
      scaffoldBackgroundColor: AppColors.white,
      dividerColor: AppColors.line,
      textTheme: _textTheme(),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        shape: Border(bottom: BorderSide(color: AppColors.line)),
        titleTextStyle: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.ink),
      ),
      filledButtonTheme: FilledButtonThemeData(style: greenButton),
      elevatedButtonTheme: ElevatedButtonThemeData(style: greenButton),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: const ButtonStyle(
          foregroundColor: WidgetStatePropertyAll(AppColors.moss),
          iconColor: WidgetStatePropertyAll(AppColors.moss),
          side: WidgetStatePropertyAll(BorderSide(color: AppColors.line, width: 1.5)),
          shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: radius14)),
          minimumSize: WidgetStatePropertyAll(Size(100, 48)),
          padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 18, vertical: 12)),
          textStyle: WidgetStatePropertyAll(TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        ),
      ),
      textButtonTheme: const TextButtonThemeData(
        style: ButtonStyle(
          foregroundColor: WidgetStatePropertyAll(AppColors.moss),
          padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 12, vertical: 10)),
          textStyle: WidgetStatePropertyAll(TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        ),
      ),
      cardTheme: const CardThemeData(
        color: AppColors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: radius16,
          side: BorderSide(color: AppColors.line),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: WidgetStateColor.resolveWith(
          (states) => states.contains(WidgetState.disabled) ? const Color(0xFFF3F4F6) : AppColors.white,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        constraints: const BoxConstraints(minHeight: 52),
        border: adminBorder,
        enabledBorder: adminBorder,
        disabledBorder: adminBorder,
        focusedBorder: const OutlineInputBorder(
          borderRadius: radius16,
          borderSide: BorderSide(color: AppColors.moss, width: 2),
        ),
        errorBorder: const OutlineInputBorder(
          borderRadius: radius16,
          borderSide: BorderSide(color: AppColors.terracotta, width: 1.5),
        ),
        focusedErrorBorder: const OutlineInputBorder(
          borderRadius: radius16,
          borderSide: BorderSide(color: AppColors.terracotta, width: 2),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.ink,
      ),
      dividerTheme: const DividerThemeData(color: AppColors.line),
    );
  }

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
