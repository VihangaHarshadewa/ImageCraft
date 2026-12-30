import 'package:flutter/material.dart';
import 'app_icons.dart';

ThemeData appTheme(Brightness b) {
  Color c(int l, int d) => Color(b == Brightness.light ? l : d);
  final s = ColorScheme.fromSeed(seedColor: const Color(0xFF6C4BF1), brightness: b).copyWith(
    primary: c(0xFF6C4BF1, 0xFFBCA7FF), onPrimary: c(0xFFFFFFFF, 0xFF22124D),
    secondaryContainer: c(0xFFEDE4FF, 0xFF35294D), onSecondaryContainer: c(0xFF4B2EC0, 0xFFD6C5FF),
    surface: c(0xFFF9F7FE, 0xFF1A1522), surfaceContainer: c(0xFFFFFFFF, 0xFF231E2E),
    surfaceContainerHighest: c(0xFFF0E9F6, 0xFF100C17),
    onSurface: c(0xFF1F1833, 0xFFF3EEFF), onSurfaceVariant: c(0xFF5C546E, 0xFFBFB5D0),
    outlineVariant: c(0xFFE2DDEC, 0xFF403850),
  );
  return ThemeData(
    colorScheme: s,
    pageTransitionsTheme: const PageTransitionsTheme(builders: {
      TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
    }),
    actionIconTheme: ActionIconThemeData(
        backButtonIconBuilder: (_) => const Icon(AppIcons.arrow_back)),
    fontFamily: 'Inter',
    sliderTheme: const SliderThemeData(trackHeight: 6, padding: EdgeInsets.symmetric(vertical: 12)),
    scaffoldBackgroundColor: s.surface,
    appBarTheme: AppBarTheme(backgroundColor: s.surface, scrolledUnderElevation: 0, toolbarHeight: 72, titleSpacing: 4, centerTitle: false,
        titleTextStyle: TextStyle(fontFamily: 'Inter', fontSize: 24, fontWeight: FontWeight.w700, color: s.onSurface)),
  );
}
