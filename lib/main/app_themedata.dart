// app_themedata.dart
// Material 3 theme data: seed-based color scheme (Material Design Utilities).
library;

import 'package:material_ui/material_ui.dart';

class AppThemeData {
  // build the theme on demand
  static ThemeData theme({Brightness brightness = Brightness.light}) =>
      ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColorConst().seed,
          brightness: brightness,
        ),
      );
}

class AppColorConst {
  const AppColorConst({this.seed = const Color.fromARGB(255, 184, 15, 27)});

  final Color seed;
}
