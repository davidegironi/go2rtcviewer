// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'go2rtc Viewer';

  @override
  String get appDescription =>
      'View the cameras served by your go2rtc servers.';

  @override
  String get notOfficial =>
      'Independent project. Not an official go2rtc application.';

  @override
  String get menuAccounts => 'Accounts';

  @override
  String get menuSettings => 'Settings';

  @override
  String get menuAbout => 'About';

  @override
  String get menuOpen => 'Open navigation menu';

  @override
  String get loginTitle => 'Connect to go2rtc';

  @override
  String get serverUrl => 'Server URL';

  @override
  String get serverUrlHint => 'http://192.168.1.100:1984';

  @override
  String get username => 'Username';

  @override
  String get usernameHint => 'go2rtc username';

  @override
  String get password => 'Password';

  @override
  String get passwordHint => 'go2rtc password';

  @override
  String get signIn => 'Sign in';

  @override
  String get retry => 'Retry';

  @override
  String get chooseAccount => 'Choose another account';

  @override
  String get restoreFailed =>
      'Connection failed. Your accounts are saved; retry or choose another account.';

  @override
  String get camerasTitle => 'Cameras';

  @override
  String get cameraFilter => 'Filter cameras';

  @override
  String get noMatchingCameras => 'No cameras match the filter';

  @override
  String get accountsTitle => 'Accounts';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get aboutTitle => 'About';

  @override
  String get selectAccount => 'Select';

  @override
  String get removeAccount => 'Remove';

  @override
  String get removeAccountConfirm =>
      'Do you really want to remove this account? The saved credentials and all associated snapshots will be deleted. The go2rtc server configuration will not be modified.';

  @override
  String get cancel => 'Cancel';

  @override
  String get noAccounts => 'No accounts configured';

  @override
  String get noStreams => 'No streams available';

  @override
  String get refresh => 'Refresh';

  @override
  String get statusOk => 'Connected';

  @override
  String get statusError => 'Connection error';

  @override
  String get statusLoading => 'Connecting...';

  @override
  String get statusNoConnection => 'Unreachable';

  @override
  String get statusUnknown => 'Unknown';

  @override
  String get streamLoading => 'Connecting to the stream...';

  @override
  String get muteAudio => 'Mute audio';

  @override
  String get enableAudio => 'Enable audio';

  @override
  String get audioUnavailable => 'No compatible audio available';

  @override
  String get audioSaveFailed =>
      'Could not save the audio preference. Please try again.';

  @override
  String get enterFullscreen => 'Enter fullscreen';

  @override
  String get exitFullscreen => 'Exit fullscreen';

  @override
  String get zoomFullscreenOnly =>
      'Pinch to zoom is available only in fullscreen mode.';

  @override
  String get streamError => 'Unable to display this stream';

  @override
  String get backToCameras => 'Back to cameras';

  @override
  String get retryStream => 'Retry connection';

  @override
  String get noSnapshot => 'No snapshot yet';

  @override
  String cameraPosition(String stream, int position, int total) {
    return '$stream — $position / $total';
  }

  @override
  String get theme => 'Theme';

  @override
  String get cameraView => 'Camera view';

  @override
  String get cameraViewList => 'List';

  @override
  String get cameraViewSmallTiles => 'Small tiles';

  @override
  String get cameraViewMediumTiles => 'Medium tiles';

  @override
  String get cameraViewLargeTiles => 'Large tiles';

  @override
  String get themeSystem => 'System default';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeLight => 'Light';

  @override
  String get aspectRatio => 'Aspect ratio';

  @override
  String get aspectKeep => 'Keep';

  @override
  String get aspectCover => 'Cover';

  @override
  String get aspectStretch => 'Stretch';

  @override
  String get language => 'Language';

  @override
  String get languageSystem => 'System default';

  @override
  String get languageEn => 'English';

  @override
  String get languageIt => 'Italiano';

  @override
  String get languageEs => 'Español';

  @override
  String get languageFr => 'Français';

  @override
  String get languageRu => 'Русский';

  @override
  String version(String version) {
    return 'Version $version';
  }

  @override
  String get license =>
      'License information is available in the project repository.';

  @override
  String get invalidUrl =>
      'Invalid server URL. Use a complete http:// or https:// address.';

  @override
  String get notLoggedIn =>
      'Authentication failed: check the go2rtc username and password.';

  @override
  String get serverNotReachable =>
      'Server not reachable: check the address, port and connection.';

  @override
  String get invalidResponse =>
      'The server response is not a valid go2rtc stream list.';

  @override
  String get noInternet => 'No network connection available.';

  @override
  String get webrtcFailed =>
      'WebRTC negotiation failed. Check that the server\'s ICE endpoints are reachable.';

  @override
  String get snapshotFailed => 'Snapshot could not be saved.';

  @override
  String get unknownError => 'An unexpected error occurred.';
}
