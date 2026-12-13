import 'package:material_ui/material_ui.dart';

/// Material-3-Theme. Nutzt die dynamischen Systemfarben (Android 12+),
/// sonst eine Palette aus der gewählten Akzentfarbe.
///
/// [arabic]: Buchstabenabstände auf 0 – gesperrte arabische Schrift bricht
/// die Verbindungen zwischen den Buchstaben auf.
ThemeData buildTheme(
  ColorScheme? dynamicScheme,
  Color seed,
  Brightness b, {
  bool arabic = false,
}) {
  final scheme = dynamicScheme != null
      ? ColorScheme.fromSeed(seedColor: dynamicScheme.primary, brightness: b)
      : ColorScheme.fromSeed(seedColor: seed, brightness: b);

  final base = ThemeData(
    colorScheme: scheme,
    useMaterial3: true,
    // Arabisch zuerst in Noto Sans Arabic, lateinische Namen fallen auf
    // Roboto zurück – und umgekehrt.
    fontFamily: arabic ? 'AppArabic' : 'AppSans',
    fontFamilyFallback: arabic ? const ['AppSans'] : const ['AppArabic'],
  );
  final t = base.textTheme;

  double ls(double v) => arabic ? 0 : v;
  var text = t.copyWith(
    displaySmall: t.displaySmall?.copyWith(
      fontWeight: FontWeight.w800,
      letterSpacing: ls(-1.2),
    ),
    headlineLarge: t.headlineLarge?.copyWith(
      fontWeight: FontWeight.w700,
      letterSpacing: ls(-0.6),
    ),
    headlineMedium: t.headlineMedium?.copyWith(
      fontWeight: FontWeight.w700,
      letterSpacing: ls(-0.4),
    ),
    titleLarge: t.titleLarge?.copyWith(fontWeight: FontWeight.w600),
    titleMedium: t.titleMedium?.copyWith(fontWeight: FontWeight.w600),
  );
  if (arabic) {
    TextStyle? z(TextStyle? s) => s?.copyWith(letterSpacing: 0);
    text = text.copyWith(
      displayLarge: z(text.displayLarge),
      displayMedium: z(text.displayMedium),
      displaySmall: z(text.displaySmall),
      headlineLarge: z(text.headlineLarge),
      headlineMedium: z(text.headlineMedium),
      headlineSmall: z(text.headlineSmall),
      titleLarge: z(text.titleLarge),
      titleMedium: z(text.titleMedium),
      titleSmall: z(text.titleSmall),
      bodyLarge: z(text.bodyLarge),
      bodyMedium: z(text.bodyMedium),
      bodySmall: z(text.bodySmall),
      labelLarge: z(text.labelLarge),
      labelMedium: z(text.labelMedium),
      labelSmall: z(text.labelSmall),
    );
  }

  return base.copyWith(
    scaffoldBackgroundColor: scheme.surface,
    textTheme: text,
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: t.titleLarge?.copyWith(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        color: scheme.onSurface,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 56),
        textStyle: t.titleMedium?.copyWith(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 24),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 52),
        textStyle: t.titleSmall?.copyWith(
          fontWeight: FontWeight.w600,
          fontSize: 15,
        ),
        shape: const StadiumBorder(),
      ),
    ),
    chipTheme: base.chipTheme.copyWith(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      // Explizite Größe: Arabische Glyphen sind höher und würden sonst im
      // Chip abgeschnitten.
      labelStyle: t.labelLarge?.copyWith(
        fontSize: 14,
        height: arabic ? 1.7 : 1.25,
        letterSpacing: ls(0.1),
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: scheme.surfaceContainer,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      clipBehavior: Clip.antiAlias,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surfaceContainerHighest,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    dialogTheme: DialogThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
    ),
  );
}

/// Pastell-Avatarfarben für Spieler, abgeleitet vom Namen – stabil je Person.
(Color bg, Color fg) avatarColors(String name, ColorScheme s) {
  final palette = <(Color, Color)>[
    (s.primaryContainer, s.onPrimaryContainer),
    (s.tertiaryContainer, s.onTertiaryContainer),
    (s.secondaryContainer, s.onSecondaryContainer),
  ];
  final h = name.codeUnits.fold<int>(0, (a, c) => (a * 31 + c) & 0x7fffffff);
  return palette[h % palette.length];
}
