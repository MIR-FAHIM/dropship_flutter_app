import 'package:flutter/material.dart';

class AppColors {
  static bool isDarkPalette = true;

  // Active palette. ThemeController switches these between dark and light.
  static Color backgroundColor = HexColor("#090D13");
  static Color secondbackgroundColor = HexColor("#121923");
  static Color thirdbackgroundColor = HexColor("#182232");
  static Color surfaceColor = HexColor("#101720");
  static Color elevatedSurfaceColor = HexColor("#1A2534");

  // Brand and accent colors
  static Color primaryColor = HexColor("#2DD4BF");
  static Color primaryLightColor = HexColor("#9BF6E8");
  static Color primarydeepLightColor = HexColor("#14B8A6");
  static Color accentViolet = HexColor("#A78BFA");
  static Color accentBlue = HexColor("#38BDF8");
  static Color accentCoral = HexColor("#FB7185");
  static Color golden = HexColor("#FBBF24");

  // Text colors
  static Color homeTextColor1 = HexColor("#F8FAFC");
  static Color homeTextColor2 = HexColor("#CBD5E1");
  static Color homeTextColor3 = HexColor("#94A3B8");

  // Status colors
  static Color redTextColor = HexColor("#FB7185");
  static Color greenTextColor = HexColor("#34D399");
  static Color redColor = HexColor("#F43F5E");

  // Cards and containers
  static Color homeCardBg = HexColor("#111827");
  static Color SectionCardBg = HexColor("#172033");
  static Color tableRowColor = HexColor("#0F172A");
  static Color SectionHighLightCardBg = HexColor("#22304A");
  static Color dividerColor = HexColor("#263244");

  // Decorative / gradients
  static Color gradientOne = HexColor("#2DD4BF");
  static Color gradientTwo = HexColor("#8B5CF6");
  static Color softPink = HexColor("#3B1F2A");
  static Color softBrwn = HexColor("#27201B");
  static Color googleBlue = HexColor("#4285F4");
  static Color googleGreen = HexColor("#34A853");
  static Color googleRed = HexColor("#EA4335");
  static Color googleYellow = HexColor("#FBBC05");

  // Text utilities
  static Color textAlt = HexColor("#A8B3C7");
  static Color textColorBlack = HexColor("#020617");

  static void applyMode(bool isDark) {
    if (isDark) {
      applyDarkPalette();
    } else {
      applyLightPalette();
    }
  }

  static void applyDarkPalette() {
    isDarkPalette = true;
    backgroundColor = HexColor("#090D13");
    secondbackgroundColor = HexColor("#121923");
    thirdbackgroundColor = HexColor("#182232");
    surfaceColor = HexColor("#101720");
    elevatedSurfaceColor = HexColor("#1A2534");
    primaryColor = HexColor("#2DD4BF");
    primaryLightColor = HexColor("#9BF6E8");
    primarydeepLightColor = HexColor("#14B8A6");
    accentViolet = HexColor("#A78BFA");
    accentBlue = HexColor("#38BDF8");
    accentCoral = HexColor("#FB7185");
    golden = HexColor("#FBBF24");
    homeTextColor1 = HexColor("#F8FAFC");
    homeTextColor2 = HexColor("#CBD5E1");
    homeTextColor3 = HexColor("#94A3B8");
    redTextColor = HexColor("#FB7185");
    greenTextColor = HexColor("#34D399");
    redColor = HexColor("#F43F5E");
    homeCardBg = HexColor("#111827");
    SectionCardBg = HexColor("#172033");
    tableRowColor = HexColor("#0F172A");
    SectionHighLightCardBg = HexColor("#22304A");
    dividerColor = HexColor("#263244");
    gradientOne = HexColor("#2DD4BF");
    gradientTwo = HexColor("#8B5CF6");
    softPink = HexColor("#3B1F2A");
    softBrwn = HexColor("#27201B");
    textAlt = HexColor("#A8B3C7");
    textColorBlack = HexColor("#020617");

   googleBlue = HexColor("#4285F4");
    googleGreen = HexColor("#34A853");
    googleRed = HexColor("#EA4335");
    googleYellow = HexColor("#FBBC05");
  }

  static void applyLightPalette() {
    isDarkPalette = false;
    backgroundColor = HexColor("#F6F8FB");
    secondbackgroundColor = HexColor("#FFFFFF");
    thirdbackgroundColor = HexColor("#E9EEF5");
    surfaceColor = HexColor("#FFFFFF");
    elevatedSurfaceColor = HexColor("#F0F7F6");
    primaryColor = HexColor("#0F9F8E");
    primaryLightColor = HexColor("#CCFBF1");
    primarydeepLightColor = HexColor("#0F766E");
    accentViolet = HexColor("#7C3AED");
    accentBlue = HexColor("#0284C7");
    accentCoral = HexColor("#E11D48");
    golden = HexColor("#D97706");
    homeTextColor1 = HexColor("#0F172A");
    homeTextColor2 = HexColor("#334155");
    homeTextColor3 = HexColor("#64748B");
    redTextColor = HexColor("#E11D48");
    greenTextColor = HexColor("#059669");
    redColor = HexColor("#DC2626");
    homeCardBg = HexColor("#FFFFFF");
    SectionCardBg = HexColor("#F8FAFC");
    tableRowColor = HexColor("#F1F5F9");
    SectionHighLightCardBg = HexColor("#E0F2FE");
    dividerColor = HexColor("#D9E2EC");
    gradientOne = HexColor("#14B8A6");
    gradientTwo = HexColor("#60A5FA");
    softPink = HexColor("#FFF1F2");
    softBrwn = HexColor("#FEF3C7");
    textAlt = HexColor("#475569");
    textColorBlack = HexColor("#020617");
    googleBlue = HexColor("#4285F4");
    googleGreen = HexColor("#34A853");
    googleRed = HexColor("#EA4335");
    googleYellow = HexColor("#FBBC05");
  }

  static ThemeData darkTheme() {
    final wasDark = isDarkPalette;
    applyDarkPalette();
    final scheme = ColorScheme.dark(
      primary: primaryColor,
      secondary: accentViolet,
      tertiary: accentCoral,
      surface: secondbackgroundColor,
      background: backgroundColor,
      error: redTextColor,
      onPrimary: textColorBlack,
      onSecondary: homeTextColor1,
      onSurface: homeTextColor1,
      onBackground: homeTextColor1,
      onError: homeTextColor1,
    );

    final baseTextTheme = ThemeData.dark().textTheme.apply(
          bodyColor: homeTextColor1,
          displayColor: homeTextColor1,
        );

    final theme = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      primaryColor: primaryColor,
      scaffoldBackgroundColor: backgroundColor,
      canvasColor: backgroundColor,
      cardColor: secondbackgroundColor,
      dividerColor: dividerColor,
      focusColor: primaryColor,
      hintColor: homeTextColor3,
      splashColor: primaryColor.withOpacity(.12),
      highlightColor: primaryColor.withOpacity(.08),
      colorScheme: scheme,
      appBarTheme: AppBarTheme(
        elevation: 0,
        centerTitle: true,
        backgroundColor: backgroundColor,
        foregroundColor: homeTextColor1,
        iconTheme: IconThemeData(color: homeTextColor1),
        titleTextStyle: TextStyle(
          color: homeTextColor1,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: secondbackgroundColor,
        selectedItemColor: primaryColor,
        unselectedItemColor: homeTextColor3,
      ),
      drawerTheme: DrawerThemeData(
        backgroundColor: secondbackgroundColor,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        elevation: 0,
        backgroundColor: primaryColor,
        foregroundColor: textColorBlack,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: textColorBlack,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: primaryColor),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceColor,
        labelStyle: TextStyle(color: homeTextColor3),
        hintStyle: TextStyle(color: homeTextColor3),
        prefixIconColor: primaryColor,
        suffixIconColor: homeTextColor3,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: dividerColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: dividerColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: primaryColor, width: 1.4),
        ),
      ),
      textTheme: baseTextTheme.copyWith(
        displayLarge: baseTextTheme.displayLarge?.copyWith(
          color: primaryColor,
          fontWeight: FontWeight.w700,
        ),
        displayMedium: baseTextTheme.displayMedium?.copyWith(
          color: primaryColor,
          fontWeight: FontWeight.w700,
        ),
        bodyMedium: baseTextTheme.bodyMedium?.copyWith(
          color: homeTextColor1,
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
        bodySmall: baseTextTheme.bodySmall?.copyWith(
          color: homeTextColor3,
          fontSize: 12,
        ),
        titleMedium: baseTextTheme.titleMedium?.copyWith(
          color: homeTextColor2,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
    applyMode(wasDark);
    return theme;
  }

  static ThemeData lightTheme() {
    final wasDark = isDarkPalette;
    applyLightPalette();
    final scheme = ColorScheme.light(
      primary: primaryColor,
      secondary: accentViolet,
      tertiary: accentCoral,
      surface: secondbackgroundColor,
      background: backgroundColor,
      error: redTextColor,
      onPrimary: Colors.white,
      onSecondary: Colors.white,
      onSurface: homeTextColor1,
      onBackground: homeTextColor1,
      onError: Colors.white,
    );

    final baseTextTheme = ThemeData.light().textTheme.apply(
          bodyColor: homeTextColor1,
          displayColor: homeTextColor1,
        );

    final theme = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      primaryColor: primaryColor,
      scaffoldBackgroundColor: backgroundColor,
      canvasColor: backgroundColor,
      cardColor: secondbackgroundColor,
      dividerColor: dividerColor,
      focusColor: primaryColor,
      hintColor: homeTextColor3,
      splashColor: primaryColor.withValues(alpha: .10),
      highlightColor: primaryColor.withValues(alpha: .06),
      colorScheme: scheme,
      appBarTheme: AppBarTheme(
        elevation: 0,
        centerTitle: true,
        backgroundColor: backgroundColor,
        foregroundColor: homeTextColor1,
        iconTheme: IconThemeData(color: homeTextColor1),
        titleTextStyle: TextStyle(
          color: homeTextColor1,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: secondbackgroundColor,
        selectedItemColor: primaryColor,
        unselectedItemColor: homeTextColor3,
      ),
      drawerTheme: DrawerThemeData(
        backgroundColor: secondbackgroundColor,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        elevation: 0,
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: primaryColor),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceColor,
        labelStyle: TextStyle(color: homeTextColor3),
        hintStyle: TextStyle(color: homeTextColor3),
        prefixIconColor: primaryColor,
        suffixIconColor: homeTextColor3,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: dividerColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: dividerColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: primaryColor, width: 1.4),
        ),
      ),
      textTheme: baseTextTheme.copyWith(
        displayLarge: baseTextTheme.displayLarge?.copyWith(
          color: primaryColor,
          fontWeight: FontWeight.w700,
        ),
        displayMedium: baseTextTheme.displayMedium?.copyWith(
          color: primaryColor,
          fontWeight: FontWeight.w700,
        ),
        bodyMedium: baseTextTheme.bodyMedium?.copyWith(
          color: homeTextColor1,
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
        bodySmall: baseTextTheme.bodySmall?.copyWith(
          color: homeTextColor3,
          fontSize: 12,
        ),
        titleMedium: baseTextTheme.titleMedium?.copyWith(
          color: homeTextColor2,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
    applyMode(wasDark);
    return theme;
  }
}

class HexColor extends Color {
  static int _getColorFromHex(String hexColor) {
    hexColor = hexColor.toUpperCase().replaceAll("#", "");
    if (hexColor.length == 6) {
      hexColor = "FF$hexColor";
    }
    return int.parse(hexColor, radix: 16);
  }

  HexColor(final String hexColor) : super(_getColorFromHex(hexColor));
}
