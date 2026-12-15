import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'l10n/strings.dart';
import 'screens/home_screen.dart';
import 'screens/share_sheets.dart';
import 'state/app_state.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  final state = await AppState.create();
  runApp(ImposterApp(state: state));
  // Leise im Hintergrund nach einer neuen Version schauen.
  if (!kIsWeb && !state.updater.isDevBuild) {
    Future.delayed(
      const Duration(seconds: 2),
      () => state.updater.check(silent: true),
    );
  }
}

class ImposterApp extends StatefulWidget {
  const ImposterApp({super.key, required this.state});

  final AppState state;

  @override
  State<ImposterApp> createState() => _ImposterAppState();
}

class _ImposterAppState extends State<ImposterApp> with WidgetsBindingObserver {
  AppState get state => widget.state;
  final _navigator = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Web: Wurde die App über einen geteilten Kategorie-Link geöffnet?
    final shared = sharedFromLaunchUrl();
    if (shared != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        final ctx = _navigator.currentContext;
        if (ctx == null) return;
        await showImportPreview(ctx, shared);
        // Link aus der Adresszeile nehmen, damit ein Neuladen nicht erneut fragt.
        SystemNavigator.routeInformationUpdated(
          uri: Uri(path: '/'),
          replace: true,
        );
      });
    }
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
      child: ListenableBuilder(
        listenable: state,
        builder: (context, _) {
          final arabic = state.lang == 'ar';
          final theme = buildTheme(arabic: arabic);
          return AnnotatedRegion<SystemUiOverlayStyle>(
            value: const SystemUiOverlayStyle(
              statusBarColor: Colors.transparent,
              statusBarIconBrightness: Brightness.light,
              statusBarBrightness: Brightness.dark,
              systemNavigationBarColor: Colors.transparent,
              systemNavigationBarIconBrightness: Brightness.light,
            ),
            child: MaterialApp(
              title: 'Imposter',
              debugShowCheckedModeBanner: false,
              locale: Locale(state.lang),
              supportedLocales: [for (final c in supportedLanguages) Locale(c)],
              localizationsDelegates: GlobalMaterialLocalizations.delegates,
              theme: theme,
              darkTheme: theme,
              themeMode: ThemeMode.dark,
              navigatorKey: _navigator,
              // Ein geteilter Link (#k=…) ist keine Route: immer beim Start beginnen.
              onGenerateInitialRoutes: (_) => [_homeRoute()],
              onGenerateRoute: (_) => _homeRoute(),
            ),
          );
        },
      ),
    );
  }
}

Route<void> _homeRoute() =>
    MaterialPageRoute(builder: (_) => const HomeScreen());
