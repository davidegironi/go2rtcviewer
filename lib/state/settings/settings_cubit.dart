/// Global settings: aspect ratio, language, theme and camera presentation.
library;

import 'dart:ui';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;

import '../../l10n/generated/app_localizations.dart';
import '../../models/app_settings.dart';
import '../../services/settings_service.dart';
import '../../utils/constants.dart';

class SettingsCubit extends Cubit<AppSettings> {
  SettingsCubit(this.service, {String? deviceLocale})
    : super(const AppSettings()) {
    _deviceLocale = deviceLocale;
  }

  final SettingsService service;
  String? _deviceLocale;

  Future<void> initialize() async => emit(await service.load());

  // System mode re-reads the device locale at each launch; an override is
  // applied immediately through MaterialApp.locale.
  Locale get locale {
    final code = state.languageMode == LanguageMode.overrideApp
        ? state.languageCode
        : _deviceLocale?.split('_').first;
    for (final supported in AppLocalizations.supportedLocales) {
      if (supported.languageCode == code) return supported;
    }
    return const Locale('en');
  }

  Future<void> setAspectRatio(AppAspectRatioMode mode) async {
    final updated = state.copyWith(aspectRatio: mode);
    emit(updated);
    await service.save(updated);
  }

  Future<void> setCameraFilter(String filter) async {
    final updated = state.copyWith(cameraFilter: filter);
    emit(updated);
    await service.save(updated);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    final updated = state.copyWith(themeMode: mode);
    emit(updated);
    await service.save(updated);
  }

  Future<void> setCameraViewMode(CameraViewMode mode) async {
    final updated = state.copyWith(cameraViewMode: mode);
    emit(updated);
    await service.save(updated);
  }

  Future<void> setAudioEnabled(bool enabled) async {
    final updated = state.copyWith(audioEnabled: enabled);
    await service.save(updated);
    emit(updated);
  }

  Future<void> setSystemLanguage() async {
    final updated = state.copyWith(
      languageMode: LanguageMode.system,
      clearLanguageCode: true,
    );
    emit(updated);
    await service.save(updated);
  }

  Future<void> setLanguageOverride(String code) async {
    final updated = state.copyWith(
      languageMode: LanguageMode.overrideApp,
      languageCode: code,
    );
    emit(updated);
    await service.save(updated);
  }
}
