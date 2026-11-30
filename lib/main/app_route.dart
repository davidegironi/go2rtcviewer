/// Named routes, following the reference app's AppRoute pattern.
library;

import 'package:material_ui/material_ui.dart';

import '../l10n/generated/app_localizations.dart';
import '../screens/about_screen.dart';
import '../screens/accounts_screen.dart';
import '../screens/camera_list_screen.dart';
import '../screens/camera_view_screen.dart';
import '../screens/login_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/splash_screen.dart';
import '../state/session/session_cubit.dart';
import '../utils/constants.dart';

class AppRoute {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.splash:
        return MaterialPageRoute<dynamic>(
          builder: (_) => const SplashScreen(),
          settings: settings,
        );
      case AppRoutes.login:
        return MaterialPageRoute<dynamic>(
          builder: (_) => const LoginScreen(),
          settings: settings,
        );
      case AppRoutes.loginRetry:
        final error = settings.arguments as AppErrorCode?;
        return MaterialPageRoute<dynamic>(
          builder: (_) => LoginScreen(retry: true, error: error),
          settings: settings,
        );
      case AppRoutes.cameraList:
        return MaterialPageRoute<dynamic>(
          builder: (_) => const CameraListScreen(),
          settings: settings,
        );
      case AppRoutes.cameraView:
        final args = settings.arguments as CameraViewArguments;
        return MaterialPageRoute<dynamic>(
          builder: (_) => CameraViewScreen(args: args),
          settings: settings,
        );
      case AppRoutes.accounts:
        return MaterialPageRoute<dynamic>(
          builder: (_) => const AccountsScreen(),
          settings: settings,
        );
      case AppRoutes.settings:
        return MaterialPageRoute<dynamic>(
          builder: (_) => const SettingsScreen(),
          settings: settings,
        );
      case AppRoutes.about:
        return MaterialPageRoute<dynamic>(
          builder: (_) => const AboutScreen(),
          settings: settings,
        );
      default:
        return MaterialPageRoute<dynamic>(
          builder: (context) => Scaffold(
            appBar: AppBar(title: Text(AppLocalizations.of(context).appTitle)),
            body: Center(
              child: Text(AppLocalizations.of(context).unknownError),
            ),
          ),
          settings: settings,
        );
    }
  }

  // Pick the root screen from the session state (no navigator stack juggling).
  static Widget rootScreen(SessionState state) => switch (state.status) {
    SessionStatus.splash => const SplashScreen(),
    SessionStatus.login => LoginScreen(error: state.error),
    SessionStatus.retry => LoginScreen(retry: true, error: state.error),
    SessionStatus.ready => const CameraListScreen(),
  };
}
