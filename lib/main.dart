import 'package:dynamic_color/dynamic_color.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'screens/home_screen.dart';
import 'state/app_state.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  final state = await AppState.create();
  runApp(ImposterApp(state: state));
}

class ImposterApp extends StatelessWidget {
  const ImposterApp({super.key, required this.state});

  final AppState state;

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
              return MaterialApp(
                title: 'Imposter',
                debugShowCheckedModeBanner: false,
                themeMode: state.themeMode,
                theme: buildTheme(
                  useDynamic ? lightDynamic.harmonized() : null,
                  seed,
                  Brightness.light,
                ),
                darkTheme: buildTheme(
                  useDynamic ? darkDynamic?.harmonized() : null,
                  seed,
                  Brightness.dark,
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
