/// Global preferences: aspect ratio, language, theme and camera presentation.
library;

import 'package:equatable/equatable.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;

import '../utils/constants.dart';

enum LanguageMode { system, overrideApp }

enum CameraViewMode { list, smallTiles, mediumTiles, largeTiles }

class AppSettings extends Equatable {
  const AppSettings({
    this.aspectRatio = AppAspectRatioMode.keep,
    this.languageMode = LanguageMode.system,
    this.languageCode,
    this.cameraFilter = '',
    this.themeMode = ThemeMode.system,
    this.cameraViewMode = CameraViewMode.list,
    this.audioEnabled = true,
  });

  final AppAspectRatioMode aspectRatio;
  final LanguageMode languageMode;
  final String? languageCode;
  final String cameraFilter;
  final ThemeMode themeMode;
  final CameraViewMode cameraViewMode;
  final bool audioEnabled;

  AppSettings copyWith({
    AppAspectRatioMode? aspectRatio,
    LanguageMode? languageMode,
    String? languageCode,
    bool clearLanguageCode = false,
    String? cameraFilter,
    ThemeMode? themeMode,
    CameraViewMode? cameraViewMode,
    bool? audioEnabled,
  }) => AppSettings(
    aspectRatio: aspectRatio ?? this.aspectRatio,
    languageMode: languageMode ?? this.languageMode,
    languageCode: clearLanguageCode
        ? null
        : (languageCode ?? this.languageCode),
    cameraFilter: cameraFilter ?? this.cameraFilter,
    themeMode: themeMode ?? this.themeMode,
    cameraViewMode: cameraViewMode ?? this.cameraViewMode,
    audioEnabled: audioEnabled ?? this.audioEnabled,
  );

  @override
  List<Object?> get props => <Object?>[
    aspectRatio,
    languageMode,
    languageCode,
    cameraFilter,
    themeMode,
    cameraViewMode,
    audioEnabled,
  ];
}
