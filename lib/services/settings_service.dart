/// Non-sensitive global preferences, persisted with shared_preferences.
library;

import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_settings.dart';
import '../utils/constants.dart';

class SettingsService {
  // ignore: prefer_initializing_formals
  SettingsService({SharedPreferences? prefs}) : _prefs = prefs;

  final SharedPreferences? _prefs;
  static const String _aspectKey = 'go2rtcviewer.settings.aspect';
  static const String _languageModeKey = 'go2rtcviewer.settings.languagemode';
  static const String _languageCodeKey = 'go2rtcviewer.settings.languagecode';
  static const String _cameraFilterKey = 'go2rtcviewer.settings.camerafilter';
  static const String _themeKey = 'go2rtcviewer.settings.theme';
  static const String _cameraViewKey = 'go2rtcviewer.settings.cameraview';
  static const String _audioEnabledKey = 'go2rtcviewer.settings.audioenabled';

  Future<SharedPreferences> get _store async =>
      _prefs ?? await SharedPreferences.getInstance();

  Future<AppSettings> load() async {
    final prefs = await _store;
    final aspectName = prefs.getString(_aspectKey);
    final modeName = prefs.getString(_languageModeKey);
    return AppSettings(
      aspectRatio: _aspectFromName(aspectName),
      languageMode: modeName == 'override'
          ? LanguageMode.overrideApp
          : LanguageMode.system,
      languageCode: prefs.getString(_languageCodeKey),
      cameraFilter: prefs.getString(_cameraFilterKey) ?? '',
      audioEnabled: prefs.getBool(_audioEnabledKey) ?? true,
      themeMode: switch (prefs.getString(_themeKey)) {
        'dark' => ThemeMode.dark,
        'light' => ThemeMode.light,
        _ => ThemeMode.system,
      },
      cameraViewMode: switch (prefs.getString(_cameraViewKey)) {
        'smallTiles' => CameraViewMode.smallTiles,
        'mediumTiles' => CameraViewMode.mediumTiles,
        'largeTiles' => CameraViewMode.largeTiles,
        _ => CameraViewMode.list,
      },
    );
  }

  Future<void> save(AppSettings settings) async {
    final prefs = await _store;
    if (!await prefs.setBool(_audioEnabledKey, settings.audioEnabled)) {
      throw StateError('Audio preference could not be saved.');
    }
    if (!await prefs.setString(_cameraFilterKey, settings.cameraFilter)) {
      throw StateError('Camera filter could not be saved.');
    }
    if (!await prefs.setString(_themeKey, settings.themeMode.name)) {
      throw StateError('Theme could not be saved.');
    }
    if (!await prefs.setString(_cameraViewKey, settings.cameraViewMode.name)) {
      throw StateError('Camera view could not be saved.');
    }
    await prefs.setString(_aspectKey, settings.aspectRatio.name);
    await prefs.setString(
      _languageModeKey,
      settings.languageMode == LanguageMode.system ? 'system' : 'override',
    );
    final code = settings.languageCode;
    if (settings.languageMode == LanguageMode.overrideApp && code != null) {
      await prefs.setString(_languageCodeKey, code);
    } else {
      await prefs.remove(_languageCodeKey);
    }
  }

  AppAspectRatioMode _aspectFromName(String? name) {
    for (final mode in AppAspectRatios.values) {
      if (mode.name == name) return mode;
    }
    return AppAspectRatioMode.keep;
  }
}
