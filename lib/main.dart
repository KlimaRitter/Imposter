import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'l10n/strings.dart';
import 'screens/home_screen.dart';
import 'state/app_state.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  final state = await AppState.create();
  runApp(ImposterApp(state: state));
}

class ImposterApp extends StatefulWidget {
  const ImposterApp({super.key, required this.state});

  final AppState state;

  @override
  State<ImposterApp> createState() => _ImposterAppState();
}

class _ImposterAppState extends State<ImposterApp> with WidgetsBindingObserver {
  AppState get state => widget.state;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Systemsprache geändert, während die App läuft.
  @override
  void didChangeLocales(List<Locale>? locales) {
    if (locales == null || locales.isEmpty) return;
    final code = locales
        .map((l) => l.languageCode)
        .firstWhere(supportedLanguages.contains, orElse: () => 'en');
    if (code != state.systemLanguage) {
      state.systemLanguage = code;
      state.setLanguage(state.languageOverride);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: state,
      child: DynamicColorBuilder(
        builder: (lightDynamic, darkDynamic) {
          state.dynamicAvailable = lightDynamic != null;
          return ListenableBuilder(
            listenable: state,
            builder: (context, _) {
              final useDynamic = state.accentIndex < 0 && lightDynamic != null;
              final seed =
                  accentSeeds[state.accentIndex < 0 ? 0 : state.accentIndex].$2;
              final arabic = state.lang == 'ar';
              return MaterialApp(
                title: 'Imposter',
                debugShowCheckedModeBanner: false,
                locale: Locale(state.lang),
                supportedLocales: [
                  for (final c in supportedLanguages) Locale(c),
                ],
                localizationsDelegates: GlobalMaterialLocalizations.delegates,
                themeMode: state.themeMode,
                theme: buildTheme(
                  useDynamic ? lightDynamic.harmonized() : null,
                  seed,
                  Brightness.light,
                  arabic: arabic,
                ),
                darkTheme: buildTheme(
                  useDynamic ? darkDynamic?.harmonized() : null,
                  seed,
                  Brightness.dark,
                  arabic: arabic,
                ),
                home: const HomeScreen(),
              );
            },
          );
        },
      ),
    );
  }
}
