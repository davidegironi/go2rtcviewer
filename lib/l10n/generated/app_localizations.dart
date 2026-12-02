// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_it.dart';
import 'app_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('it'),
    Locale('ru'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'go2rtc Viewer'**
  String get appTitle;

  /// No description provided for @appDescription.
  ///
  /// In en, this message translates to:
  /// **'View the cameras served by your go2rtc servers.'**
  String get appDescription;

  /// No description provided for @notOfficial.
  ///
  /// In en, this message translates to:
  /// **'Independent project. Not an official go2rtc application.'**
  String get notOfficial;

  /// No description provided for @menuAccounts.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get menuAccounts;

  /// No description provided for @menuSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get menuSettings;

  /// No description provided for @menuAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get menuAbout;

  /// No description provided for @menuOpen.
  ///
  /// In en, this message translates to:
  /// **'Open navigation menu'**
  String get menuOpen;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Connect to go2rtc'**
  String get loginTitle;

  /// No description provided for @serverUrl.
  ///
  /// In en, this message translates to:
  /// **'Server URL'**
  String get serverUrl;

  /// No description provided for @serverUrlHint.
  ///
  /// In en, this message translates to:
  /// **'http://192.168.1.100:1984'**
  String get serverUrlHint;

  /// No description provided for @username.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get username;

  /// No description provided for @usernameHint.
  ///
  /// In en, this message translates to:
  /// **'go2rtc username'**
  String get usernameHint;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'go2rtc password'**
  String get passwordHint;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @chooseAccount.
  ///
  /// In en, this message translates to:
  /// **'Choose another account'**
  String get chooseAccount;

  /// No description provided for @restoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Connection failed. Your accounts are saved; retry or choose another account.'**
  String get restoreFailed;

  /// No description provided for @camerasTitle.
  ///
  /// In en, this message translates to:
  /// **'Cameras'**
  String get camerasTitle;

  /// No description provided for @cameraFilter.
  ///
  /// In en, this message translates to:
  /// **'Filter cameras'**
  String get cameraFilter;

  /// No description provided for @noMatchingCameras.
  ///
  /// In en, this message translates to:
  /// **'No cameras match the filter'**
  String get noMatchingCameras;

  /// No description provided for @accountsTitle.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get accountsTitle;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @aboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutTitle;

  /// No description provided for @selectAccount.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get selectAccount;

  /// No description provided for @removeAccount.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get removeAccount;

  /// No description provided for @removeAccountConfirm.
  ///
  /// In en, this message translates to:
  /// **'Do you really want to remove this account? The saved credentials and all associated snapshots will be deleted. The go2rtc server configuration will not be modified.'**
  String get removeAccountConfirm;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @noAccounts.
  ///
  /// In en, this message translates to:
  /// **'No accounts configured'**
  String get noAccounts;

  /// No description provided for @noStreams.
  ///
  /// In en, this message translates to:
  /// **'No streams available'**
  String get noStreams;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @statusOk.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get statusOk;

  /// No description provided for @statusError.
  ///
  /// In en, this message translates to:
  /// **'Connection error'**
  String get statusError;

  /// No description provided for @statusLoading.
  ///
  /// In en, this message translates to:
  /// **'Connecting...'**
  String get statusLoading;

  /// No description provided for @statusNoConnection.
  ///
  /// In en, this message translates to:
  /// **'Unreachable'**
  String get statusNoConnection;

  /// No description provided for @statusUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get statusUnknown;

  /// No description provided for @streamLoading.
  ///
  /// In en, this message translates to:
  /// **'Connecting to the stream...'**
  String get streamLoading;

  /// No description provided for @muteAudio.
  ///
  /// In en, this message translates to:
  /// **'Mute audio'**
  String get muteAudio;

  /// No description provided for @enableAudio.
  ///
  /// In en, this message translates to:
  /// **'Enable audio'**
  String get enableAudio;

  /// No description provided for @audioUnavailable.
  ///
  /// In en, this message translates to:
  /// **'No compatible audio available'**
  String get audioUnavailable;

  /// No description provided for @audioSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the audio preference. Please try again.'**
  String get audioSaveFailed;

  /// No description provided for @enterFullscreen.
  ///
  /// In en, this message translates to:
  /// **'Enter fullscreen'**
  String get enterFullscreen;

  /// No description provided for @exitFullscreen.
  ///
  /// In en, this message translates to:
  /// **'Exit fullscreen'**
  String get exitFullscreen;

  /// No description provided for @zoomFullscreenOnly.
  ///
  /// In en, this message translates to:
  /// **'Pinch to zoom is available only in fullscreen mode.'**
  String get zoomFullscreenOnly;

  /// No description provided for @streamError.
  ///
  /// In en, this message translates to:
  /// **'Unable to display this stream'**
  String get streamError;

  /// No description provided for @backToCameras.
  ///
  /// In en, this message translates to:
  /// **'Back to cameras'**
  String get backToCameras;

  /// No description provided for @retryStream.
  ///
  /// In en, this message translates to:
  /// **'Retry connection'**
  String get retryStream;

  /// No description provided for @noSnapshot.
  ///
  /// In en, this message translates to:
  /// **'No snapshot yet'**
  String get noSnapshot;

  /// No description provided for @cameraPosition.
  ///
  /// In en, this message translates to:
  /// **'{stream} — {position} / {total}'**
  String cameraPosition(String stream, int position, int total);

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @cameraView.
  ///
  /// In en, this message translates to:
  /// **'Camera view'**
  String get cameraView;

  /// No description provided for @cameraViewList.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get cameraViewList;

  /// No description provided for @cameraViewSmallTiles.
  ///
  /// In en, this message translates to:
  /// **'Small tiles'**
  String get cameraViewSmallTiles;

  /// No description provided for @cameraViewMediumTiles.
  ///
  /// In en, this message translates to:
  /// **'Medium tiles'**
  String get cameraViewMediumTiles;

  /// No description provided for @cameraViewLargeTiles.
  ///
  /// In en, this message translates to:
  /// **'Large tiles'**
  String get cameraViewLargeTiles;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get themeSystem;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @aspectRatio.
  ///
  /// In en, this message translates to:
  /// **'Aspect ratio'**
  String get aspectRatio;

  /// No description provided for @aspectKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get aspectKeep;

  /// No description provided for @aspectCover.
  ///
  /// In en, this message translates to:
  /// **'Cover'**
  String get aspectCover;

  /// No description provided for @aspectStretch.
  ///
  /// In en, this message translates to:
  /// **'Stretch'**
  String get aspectStretch;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get languageSystem;

  /// No description provided for @languageEn.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEn;

  /// No description provided for @languageIt.
  ///
  /// In en, this message translates to:
  /// **'Italiano'**
  String get languageIt;

  /// No description provided for @languageEs.
  ///
  /// In en, this message translates to:
  /// **'Español'**
  String get languageEs;

  /// No description provided for @languageFr.
  ///
  /// In en, this message translates to:
  /// **'Français'**
  String get languageFr;

  /// No description provided for @languageRu.
  ///
  /// In en, this message translates to:
  /// **'Русский'**
  String get languageRu;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String version(String version);

  /// No description provided for @license.
  ///
  /// In en, this message translates to:
  /// **'License information is available in the project repository.'**
  String get license;

  /// No description provided for @invalidUrl.
  ///
  /// In en, this message translates to:
  /// **'Invalid server URL. Use a complete http:// or https:// address.'**
  String get invalidUrl;

  /// No description provided for @notLoggedIn.
  ///
  /// In en, this message translates to:
  /// **'Authentication failed: check the go2rtc username and password.'**
  String get notLoggedIn;

  /// No description provided for @serverNotReachable.
  ///
  /// In en, this message translates to:
  /// **'Server not reachable: check the address, port and connection.'**
  String get serverNotReachable;

  /// No description provided for @invalidResponse.
  ///
  /// In en, this message translates to:
  /// **'The server response is not a valid go2rtc stream list.'**
  String get invalidResponse;

  /// No description provided for @noInternet.
  ///
  /// In en, this message translates to:
  /// **'No network connection available.'**
  String get noInternet;

  /// No description provided for @webrtcFailed.
  ///
  /// In en, this message translates to:
  /// **'WebRTC negotiation failed. Check that the server\'s ICE endpoints are reachable.'**
  String get webrtcFailed;

  /// No description provided for @snapshotFailed.
  ///
  /// In en, this message translates to:
  /// **'Snapshot could not be saved.'**
  String get snapshotFailed;

  /// No description provided for @unknownError.
  ///
  /// In en, this message translates to:
  /// **'An unexpected error occurred.'**
  String get unknownError;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es', 'fr', 'it', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'it':
      return AppLocalizationsIt();
    case 'ru':
      return AppLocalizationsRu();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
