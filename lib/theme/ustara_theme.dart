import 'package:material_ui/material_ui.dart';

/// One colour set for the whole app. The owner picks one in Backoffice.
class UstaraPalette {
  const UstaraPalette({
    required this.id,
    required this.background,
    required this.raised,
    required this.line,
    required this.accent,
    required this.accentDark,
    required this.text,
    required this.muted,
    this.onAccent = const Color(0xFF17191E),
    this.dark = true,
  });
  final String id;
  final Color background;
  final Color raised;
  final Color line;
  final Color accent;
  final Color accentDark;
  final Color text;
  final Color muted;
  final Color onAccent;
  final bool dark;
}

const ustaraPalettes = <UstaraPalette>[
  UstaraPalette(
    id: 'brass',
    background: Color(0xFF17191E),
    raised: Color(0xFF22252C),
    line: Color(0xFF33373F),
    accent: Color(0xFFC9A45C),
    accentDark: Color(0xFF8A6A2B),
    text: Color(0xFFF4EFE6),
    muted: Color(0xFFB9B3A8),
  ),
  UstaraPalette(
    id: 'royal',
    background: Color(0xFF111827),
    raised: Color(0xFF1C2537),
    line: Color(0xFF2E3A52),
    accent: Color(0xFFD4AF37),
    accentDark: Color(0xFF8C7320),
    text: Color(0xFFF3F4F6),
    muted: Color(0xFFA9B1C2),
  ),
  UstaraPalette(
    id: 'emerald',
    background: Color(0xFF0F1D19),
    raised: Color(0xFF182A25),
    line: Color(0xFF284039),
    accent: Color(0xFF5CC9A0),
    accentDark: Color(0xFF2E7D62),
    text: Color(0xFFEFF6F2),
    muted: Color(0xFFA6BDB4),
  ),
  UstaraPalette(
    id: 'crimson',
    background: Color(0xFF1A1315),
    raised: Color(0xFF261C1F),
    line: Color(0xFF3B2C30),
    accent: Color(0xFFE07A5F),
    accentDark: Color(0xFF9C4A35),
    text: Color(0xFFF7EFEC),
    muted: Color(0xFFC2B1AC),
  ),
  UstaraPalette(
    id: 'ivory',
    background: Color(0xFFF4EFE6),
    raised: Color(0xFFFFFBF4),
    line: Color(0xFFDDD3C2),
    accent: Color(0xFF8A6A2B),
    accentDark: Color(0xFF6B5020),
    text: Color(0xFF17191E),
    muted: Color(0xFF5E5A52),
    onAccent: Color(0xFFFFFBF4),
    dark: false,
  ),
];

UstaraPalette paletteById(String? id) =>
    ustaraPalettes.firstWhere((p) => p.id == id, orElse: () => ustaraPalettes.first);

/// Brand colours, read from the palette in use. Names keep the original
/// USTARA words: brass is the accent, charcoal the background, ivory the text.
class UstaraColors {
  static UstaraPalette palette = ustaraPalettes.first;
  static Color get charcoal => palette.dark ? palette.background : palette.onAccent;
  static Color get charcoalRaised => palette.raised;
  static Color get charcoalLine => palette.line;
  static Color get brass => palette.accent;
  static Color get darkBrass => palette.accentDark;
  static Color get ivory => palette.text;
  static Color get ivoryMuted => palette.muted;
  static Color get text => palette.text;
  static Color get background => palette.background;
  static const ok = Color(0xFF5FB37C);
  static const warn = Color(0xFFE0A33A);
  static const danger = Color(0xFFE0605A);
}

ThemeData ustaraTheme({required bool urdu}) {
  final body = urdu ? 'NotoNastaliqUrdu' : 'Inter';
  final heading = urdu ? 'NotoNastaliqUrdu' : 'Cinzel';
  final p = UstaraColors.palette;
  final scheme = ColorScheme(
    brightness: p.dark ? Brightness.dark : Brightness.light,
    primary: p.accent,
    onPrimary: p.onAccent,
    secondary: p.accent,
    onSecondary: p.onAccent,
    error: UstaraColors.danger,
    onError: Colors.white,
    surface: p.background,
    onSurface: p.text,
    surfaceContainerHighest: p.raised,
    outline: p.line,
  );
  final base = ThemeData(
    colorScheme: scheme,
    useMaterial3: true,
    fontFamily: body,
    fontFamilyFallback: const ['Inter', 'NotoNastaliqUrdu'],
  );
  final text = base.textTheme.apply(bodyColor: UstaraColors.ivory, displayColor: UstaraColors.ivory);
  return base.copyWith(
    scaffoldBackgroundColor: p.background,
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
      backgroundColor: p.background,
      foregroundColor: p.text,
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
        side: BorderSide(color: UstaraColors.charcoalLine),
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
        side: BorderSide(color: UstaraColors.brass),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    chipTheme: base.chipTheme.copyWith(
      backgroundColor: UstaraColors.charcoalRaised,
      selectedColor: UstaraColors.brass,
      side: BorderSide(color: UstaraColors.charcoalLine),
      labelStyle: TextStyle(
        fontFamily: body,
        fontFamilyFallback: const ['Inter', 'NotoNastaliqUrdu'],
        color: UstaraColors.ivory,
      ),
      secondaryLabelStyle: TextStyle(
        fontFamily: body,
        fontFamilyFallback: const ['Inter', 'NotoNastaliqUrdu'],
        color: UstaraColors.charcoal,
      ),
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
        borderSide: BorderSide(color: UstaraColors.charcoalLine),
      ),
    ),
    dividerColor: UstaraColors.charcoalLine,
  );
}
