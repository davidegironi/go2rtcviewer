/// Application-wide constants and shared enums
library;

class PrefsKeys {
  static const String settings = 'go2rtcviewer.settings';
  static const String activeAccount = 'go2rtcviewer.activeaccount';
}

class AppRoutes {
  static const String splash = '/splash';
  static const String login = '/login';
  static const String loginRetry = '/loginretry';
  static const String cameraList = '/cameralist';
  static const String cameraView = '/cameraview';
  static const String accounts = '/accounts';
  static const String settings = '/settings';
  static const String about = '/about';
}

// supported application languages (see l10n/ arb files)
class AppLanguages {
  static const List<String> codes = <String>['en', 'it', 'es', 'fr', 'ru'];
}

// aspect ratio options for camera view
class AppAspectRatios {
  static const List<AppAspectRatioMode> values = <AppAspectRatioMode>[
    AppAspectRatioMode.keep,
    AppAspectRatioMode.cover,
    AppAspectRatioMode.stretch,
  ];
}

enum AppAspectRatioMode { keep, cover, stretch }

// per-account connection / stream status
class AppAccountStatuses {
  static const List<AppAccountStatus> values = <AppAccountStatus>[
    AppAccountStatus.unknown,
    AppAccountStatus.loading,
    AppAccountStatus.ok,
    AppAccountStatus.error,
    AppAccountStatus.noConnection,
  ];
}

enum AppAccountStatus { unknown, loading, ok, error, noConnection }

// error codes: the screens map these to l10n getters (gen-l10n has no
// dynamic key lookup, so codes travel as enums and are switched locally)
class AppErrorCodes {
  static const List<AppErrorCode> values = <AppErrorCode>[
    AppErrorCode.invalidUrl,
    AppErrorCode.notLoggedIn,
    AppErrorCode.serverNotReachable,
    AppErrorCode.invalidResponse,
    AppErrorCode.noInternet,
    AppErrorCode.webrtcFailed,
    AppErrorCode.snapshotFailed,
    AppErrorCode.unknown,
  ];
}

enum AppErrorCode {
  invalidUrl,
  notLoggedIn,
  serverNotReachable,
  invalidResponse,
  noInternet,
  webrtcFailed,
  snapshotFailed,
  unknown,
}
