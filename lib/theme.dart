import 'package:material_ui/material_ui.dart';

import 'widgets/groovy.dart';

/// Theme „Groovy Seventies“: dunkles Petrol, cremefarbene Schrift,
/// Regenbogen-Akzente. Überschriften in Shrikhand, Text in DM Sans.
///
/// [arabic]: Shrikhand hat keine arabischen Zeichen – dort übernimmt
/// Noto Sans Arabic (fett) auch die Überschriften. Buchstabenabstände auf 0,
/// weil gesperrte arabische Schrift die Verbindungen aufbricht.
ThemeData buildTheme({bool arabic = false}) {
  const scheme = ColorScheme(
    brightness: Brightness.dark,
    primary: Groovy.yellow,
    onPrimary: Groovy.plum,
    primaryContainer: Groovy.grape,
    onPrimaryContainer: Groovy.cream,
    secondary: Groovy.teal,
    onSecondary: Color(0xFF06292B),
    secondaryContainer: Groovy.cream,
    onSecondaryContainer: Color(0xFF5A1F8F),
    tertiary: Groovy.pink,
    onTertiary: Groovy.plum,
    tertiaryContainer: Groovy.orange,
    onTertiaryContainer: Groovy.plum,
    error: Color(0xFFFF8FA8),
    onError: Groovy.plum,
    errorContainer: Groovy.pink,
    onErrorContainer: Groovy.plum,
    surface: Groovy.petrol,
    onSurface: Groovy.cream,
    onSurfaceVariant: Groovy.creamMuted,
    surfaceContainerLowest: Color(0xFF09343A),
    surfaceContainerLow: Color(0xFF0D4A4D),
    surfaceContainer: Groovy.petrolCard,
    surfaceContainerHigh: Groovy.petrolHigh,
    surfaceContainerHighest: Color(0xFF1B7072),
    outline: Color(0x99FFF1DC),
    outlineVariant: Color(0x33FFF1DC),
    inverseSurface: Groovy.cream,
    onInverseSurface: Groovy.plum,
    inversePrimary: Groovy.grape,
    shadow: Colors.black,
    scrim: Colors.black,
    surfaceTint: Colors.transparent,
  );

  final body = arabic ? 'AppArabic' : 'AppSans';
  final fallback = arabic ? const ['AppSans'] : const ['AppArabic'];
  final base = ThemeData(
    colorScheme: scheme,
    useMaterial3: true,
    fontFamily: body,
    fontFamilyFallback: fallback,
  );

  double ls(double v) => arabic ? 0 : v;
  // Überschriften: Shrikhand (nur ein Schnitt) – auf Arabisch Noto ExtraBold.
  TextStyle? display(TextStyle? s, double size) => s?.copyWith(
    fontFamily: arabic ? 'AppArabic' : 'Groovy',
    fontFamilyFallback: fallback,
    fontWeight: arabic ? FontWeight.w800 : FontWeight.w400,
    fontSize: size,
    height: arabic ? 1.35 : 1.08,
    letterSpacing: 0,
  );

  TextStyle? content(TextStyle? s, double size) => s?.copyWith(
    fontFamily: arabic ? 'AppArabic' : 'AppSans',
    fontFamilyFallback: fallback,
    fontWeight: FontWeight.w800,
    fontSize: size,
    height: arabic ? 1.35 : 1.1,
    letterSpacing: arabic ? 0 : -size * 0.025,
  );

  final t = base.textTheme.apply(
    bodyColor: Groovy.cream,
    displayColor: Groovy.cream,
  );
  final text = t.copyWith(
    // Inhalte, die man sofort lesen muss (Wort, Namen, Timer): klare,
    // sehr fette Grotesk statt der verschnörkelten Shrikhand.
    displayLarge: content(t.displayLarge, 60),
    displayMedium: content(t.displayMedium, 48),
    displaySmall: content(t.displaySmall, 38),
    headlineLarge: display(t.headlineLarge, 44),
    headlineMedium: display(t.headlineMedium, 32),
    headlineSmall: t.headlineSmall?.copyWith(
      fontSize: 24,
      fontWeight: FontWeight.w800,
    ),
    titleLarge: t.titleLarge?.copyWith(
      fontSize: 22,
      fontWeight: FontWeight.w800,
    ),
    titleMedium: t.titleMedium?.copyWith(
      fontSize: 16,
      fontWeight: FontWeight.w800,
      letterSpacing: ls(0),
    ),
    titleSmall: t.titleSmall?.copyWith(
      fontSize: 14,
      fontWeight: FontWeight.w700,
      letterSpacing: ls(0.1),
    ),
    bodyLarge: t.bodyLarge?.copyWith(fontSize: 16, letterSpacing: ls(0.1)),
    bodyMedium: t.bodyMedium?.copyWith(fontSize: 14, letterSpacing: ls(0.1)),
    bodySmall: t.bodySmall?.copyWith(fontSize: 12, letterSpacing: ls(0.2)),
    labelLarge: t.labelLarge?.copyWith(
      fontSize: 14,
      fontWeight: FontWeight.w700,
      letterSpacing: ls(0.1),
    ),
    labelMedium: t.labelMedium?.copyWith(
      fontSize: 12,
      fontWeight: FontWeight.w700,
      letterSpacing: ls(0.3),
    ),
    labelSmall: t.labelSmall?.copyWith(
      fontSize: 11,
      fontWeight: FontWeight.w700,
      letterSpacing: ls(0.4),
    ),
  );

  const pill = StadiumBorder();
  return base.copyWith(
    scaffoldBackgroundColor: Groovy.petrol,
    textTheme: text,
    iconTheme: const IconThemeData(color: Groovy.cream),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      foregroundColor: Groovy.cream,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: text.titleLarge,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 56),
        textStyle: text.titleMedium,
        shape: pill,
        padding: const EdgeInsets.symmetric(horizontal: 24),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 52),
        foregroundColor: Groovy.cream,
        side: const BorderSide(color: Groovy.cream, width: 1.5),
        textStyle: text.titleSmall?.copyWith(fontSize: 15),
        shape: pill,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: Groovy.yellow,
        textStyle: text.labelLarge,
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(foregroundColor: Groovy.cream),
    ),
    chipTheme: ChipThemeData(
      shape: pill,
      side: BorderSide.none,
      color: WidgetStateProperty.resolveWith(
        (st) => st.contains(WidgetState.selected)
            ? Groovy.cream
            : Groovy.cream.withValues(alpha: 0.12),
      ),
      checkmarkColor: _chipSelectedInk,
      deleteIconColor: Groovy.creamMuted,
      iconTheme: const IconThemeData(color: Groovy.cream, size: 18),
      labelStyle: text.labelLarge?.copyWith(
        color: WidgetStateColor.resolveWith(
          (st) => st.contains(WidgetState.selected)
              ? _chipSelectedInk
              : Groovy.cream,
        ),
        height: arabic ? 1.7 : 1.25,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (s) =>
            s.contains(WidgetState.selected) ? Groovy.cream : Groovy.creamMuted,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected)
            ? Groovy.teal
            : Groovy.cream.withValues(alpha: 0.12),
      ),
      trackOutlineColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected)
            ? Colors.transparent
            : Groovy.creamMuted,
      ),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: Groovy.yellow,
      linearTrackColor: Color(0x33FFF1DC),
      circularTrackColor: Color(0x22FFF1DC),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: Groovy.petrolCard,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      clipBehavior: Clip.antiAlias,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Groovy.cream.withValues(alpha: 0.1),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: const BorderSide(color: Groovy.yellow, width: 2),
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Color(0xFF0E4A4D),
      dragHandleColor: Groovy.creamMuted,
      showDragHandle: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: Groovy.cream,
      contentTextStyle: text.bodyMedium?.copyWith(color: Groovy.plum),
      actionTextColor: Groovy.grape,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: const Color(0xFF0E4A4D),
      titleTextStyle: text.headlineSmall,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
    ),
    dividerTheme: const DividerThemeData(color: Color(0x26FFF1DC)),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: Groovy.yellow,
      selectionColor: Groovy.pink.withValues(alpha: 0.4),
      selectionHandleColor: Groovy.yellow,
    ),
  );
}

const _chipSelectedInk = Color(0xFF5A1F8F);

/// Avatarfarben für Spieler, abgeleitet vom Namen – stabil je Person.
(Color bg, Color fg) avatarColors(String name, ColorScheme s) =>
    (Groovy.avatar(name), Groovy.plum);
