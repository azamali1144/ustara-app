import 'package:material_ui/material_ui.dart';

/// USTARA Barber Co. brand: charcoal, brass and ivory; Cinzel for headings,
/// Inter for text, Noto Nastaliq Urdu for Urdu.
class UstaraColors {
  static const charcoal = Color(0xFF17191E);
  static const charcoalRaised = Color(0xFF22252C);
  static const charcoalLine = Color(0xFF33373F);
  static const brass = Color(0xFFC9A45C);
  static const darkBrass = Color(0xFF8A6A2B);
  static const ivory = Color(0xFFF4EFE6);
  static const ivoryMuted = Color(0xFFB9B3A8);
  static const ok = Color(0xFF5FB37C);
  static const warn = Color(0xFFE0A33A);
  static const danger = Color(0xFFE0605A);
}

ThemeData ustaraTheme({required bool urdu}) {
  final body = urdu ? 'NotoNastaliqUrdu' : 'Inter';
  final heading = urdu ? 'NotoNastaliqUrdu' : 'Cinzel';
  const scheme = ColorScheme(
    brightness: Brightness.dark,
    primary: UstaraColors.brass,
    onPrimary: UstaraColors.charcoal,
    secondary: UstaraColors.brass,
    onSecondary: UstaraColors.charcoal,
    error: UstaraColors.danger,
    onError: UstaraColors.ivory,
    surface: UstaraColors.charcoal,
    onSurface: UstaraColors.ivory,
    surfaceContainerHighest: UstaraColors.charcoalRaised,
    outline: UstaraColors.charcoalLine,
  );
  final base = ThemeData(
    colorScheme: scheme,
    useMaterial3: true,
    fontFamily: body,
    fontFamilyFallback: const ['Inter', 'NotoNastaliqUrdu'],
  );
  final text = base.textTheme.apply(bodyColor: UstaraColors.ivory, displayColor: UstaraColors.ivory);
  return base.copyWith(
    scaffoldBackgroundColor: UstaraColors.charcoal,
    textTheme: text.copyWith(
      headlineLarge: text.headlineLarge?.copyWith(fontFamily: heading, color: UstaraColors.brass, letterSpacing: 1.5),
      headlineMedium: text.headlineMedium?.copyWith(fontFamily: heading, color: UstaraColors.brass, letterSpacing: 1.2),
      headlineSmall: text.headlineSmall?.copyWith(fontFamily: heading, color: UstaraColors.brass, letterSpacing: 1),
      titleLarge: text.titleLarge?.copyWith(fontFamily: heading, letterSpacing: 0.8),
      // Nastaliq reads small: body text in Urdu is a step larger.
      bodyMedium: urdu ? text.bodyMedium?.copyWith(fontSize: 15) : text.bodyMedium,
      bodyLarge: urdu ? text.bodyLarge?.copyWith(fontSize: 17) : text.bodyLarge,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: UstaraColors.charcoal,
      foregroundColor: UstaraColors.ivory,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(fontFamily: heading, fontSize: 20, color: UstaraColors.brass, letterSpacing: 1.5),
    ),
    cardTheme: CardThemeData(
      color: UstaraColors.charcoalRaised,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: UstaraColors.charcoalLine),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: UstaraColors.brass,
        foregroundColor: UstaraColors.charcoal,
        minimumSize: const Size(64, 52),
        textStyle: TextStyle(fontFamily: body, fontWeight: FontWeight.w700, fontSize: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: UstaraColors.brass,
        minimumSize: const Size(64, 52),
        side: const BorderSide(color: UstaraColors.brass),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    chipTheme: base.chipTheme.copyWith(
      backgroundColor: UstaraColors.charcoalRaised,
      selectedColor: UstaraColors.brass,
      side: const BorderSide(color: UstaraColors.charcoalLine),
      labelStyle: TextStyle(fontFamily: body, color: UstaraColors.ivory),
      secondaryLabelStyle: TextStyle(fontFamily: body, color: UstaraColors.charcoal),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: UstaraColors.charcoalRaised,
      indicatorColor: UstaraColors.brass,
      iconTheme: WidgetStateProperty.resolveWith(
        (s) => IconThemeData(color: s.contains(WidgetState.selected) ? UstaraColors.charcoal : UstaraColors.ivoryMuted),
      ),
      labelTextStyle: WidgetStateProperty.all(TextStyle(fontSize: urdu ? 13 : 12, color: UstaraColors.ivory)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: UstaraColors.charcoalRaised,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: UstaraColors.charcoalLine),
      ),
    ),
    dividerColor: UstaraColors.charcoalLine,
  );
}
