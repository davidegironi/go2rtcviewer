/// Maps shared error codes to localized messages (gen-l10n has typed getters,
/// so there is no dynamic string-key lookup).
library;

import '../l10n/generated/app_localizations.dart';
import 'constants.dart';

String errorMessage(AppLocalizations l10n, AppErrorCode? code) {
  switch (code) {
    case AppErrorCode.invalidUrl:
      return l10n.invalidUrl;
    case AppErrorCode.notLoggedIn:
      return l10n.notLoggedIn;
    case AppErrorCode.serverNotReachable:
      return l10n.serverNotReachable;
    case AppErrorCode.invalidResponse:
      return l10n.invalidResponse;
    case AppErrorCode.noInternet:
      return l10n.noInternet;
    case AppErrorCode.webrtcFailed:
      return l10n.webrtcFailed;
    case AppErrorCode.snapshotFailed:
      return l10n.snapshotFailed;
    case AppErrorCode.unknown:
      return l10n.unknownError;
    case null:
      return l10n.unknownError;
  }
}

String statusMessage(AppLocalizations l10n, AppAccountStatus status) {
  switch (status) {
    case AppAccountStatus.ok:
      return l10n.statusOk;
    case AppAccountStatus.error:
      return l10n.statusError;
    case AppAccountStatus.loading:
      return l10n.statusLoading;
    case AppAccountStatus.noConnection:
      return l10n.statusNoConnection;
    case AppAccountStatus.unknown:
      return l10n.statusUnknown;
  }
}
