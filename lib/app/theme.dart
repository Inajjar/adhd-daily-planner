import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'brand.dart';

ThemeData buildAdhdDailyPlannerTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: Brand.indigo,
    primary: Brand.indigo,
    secondary: Brand.mint,
    surface: Colors.white,
    onSurface: Brand.ink,
    brightness: Brightness.light,
  );

  TextStyle display(double size, FontWeight weight, {double tracking = 0}) =>
      TextStyle(
        fontFamily: Brand.display,
        fontSize: size,
        fontWeight: weight,
        letterSpacing: tracking,
        height: 1.1,
        color: Brand.ink,
      );

  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: Brand.mist,
    useMaterial3: true,
    fontFamily: Brand.body,
    textTheme: TextTheme(
      displayLarge: display(56, FontWeight.w800, tracking: -1.5),
      displayMedium: display(44, FontWeight.w800, tracking: -1.2),
      displaySmall: display(36, FontWeight.w800, tracking: -0.9),
      headlineMedium: display(28, FontWeight.w700, tracking: -0.5),
      headlineSmall: display(24, FontWeight.w700, tracking: -0.3),
      titleLarge: display(20, FontWeight.w700, tracking: -0.2),
      titleMedium: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: Brand.ink,
      ),
      titleSmall: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: Brand.ink,
      ),
      bodyLarge: const TextStyle(fontSize: 16, height: 1.4, color: Brand.ink),
      bodyMedium: const TextStyle(
        fontSize: 14,
        height: 1.4,
        color: Brand.inkSoft,
      ),
      labelLarge: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      centerTitle: false,
      foregroundColor: Brand.ink,
      titleTextStyle: TextStyle(
        fontFamily: Brand.display,
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: Brand.ink,
      ),
      // A transparent app bar makes Flutter pick light status bar icons,
      // which are invisible on the light background.
      systemOverlayStyle: SystemUiOverlayStyle.dark,
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: Brand.line),
      ),
      margin: EdgeInsets.zero,
    ),
    chipTheme: ChipThemeData(
      backgroundColor: Colors.white,
      selectedColor: Brand.indigo,
      secondarySelectedColor: Brand.indigo,
      labelStyle: const TextStyle(fontWeight: FontWeight.w600),
      side: const BorderSide(color: Brand.line),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: Brand.indigo,
        foregroundColor: Colors.white,
        minimumSize: const Size(64, 56),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        textStyle: const TextStyle(
          fontFamily: Brand.body,
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: Brand.ink,
        minimumSize: const Size(64, 52),
        side: const BorderSide(color: Brand.line, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        textStyle: const TextStyle(
          fontFamily: Brand.body,
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: Brand.indigo,
        textStyle: const TextStyle(
          fontFamily: Brand.body,
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: Brand.indigo,
      foregroundColor: Colors.white,
      elevation: 2,
      shape: StadiumBorder(),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      indicatorColor: Brand.tint,
      elevation: 0,
      height: 68,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          fontSize: 12,
          fontWeight:
              states.contains(WidgetState.selected)
                  ? FontWeight.w700
                  : FontWeight.w500,
          color:
              states.contains(WidgetState.selected)
                  ? Brand.indigo
                  : Brand.inkSoft,
        ),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color:
              states.contains(WidgetState.selected)
                  ? Brand.indigo
                  : Brand.inkSoft,
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: Brand.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: Brand.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: Brand.indigo, width: 1.5),
      ),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: Brand.indigo,
      linearTrackColor: Brand.tint,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: Brand.ink,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    dividerTheme: const DividerThemeData(color: Brand.line, thickness: 1),
  );
}
