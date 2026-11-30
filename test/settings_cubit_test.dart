import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:go2rtcviewer/models/app_settings.dart';
import 'package:go2rtcviewer/services/settings_service.dart';
import 'package:go2rtcviewer/state/settings/settings_cubit.dart';
import 'package:go2rtcviewer/utils/constants.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:shared_preferences/shared_preferences.dart';

class FakeSettingsService extends SettingsService {
  FakeSettingsService(this.initial) : super();
  AppSettings initial;
  AppSettings? saved;

  @override
  Future<AppSettings> load() async => initial;

  @override
  Future<void> save(AppSettings settings) async => saved = settings;
}

void main() {
  test(
    'audio defaults on and the shared preference survives restarts',
    () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final cubit = SettingsCubit(SettingsService());
      await cubit.initialize();
      addTearDown(cubit.close);
      expect(cubit.state.audioEnabled, isTrue);

      await cubit.setCameraFilter('Entrance');
      for (final enabled in [false, true, false]) {
        await cubit.setAudioEnabled(enabled);
        expect(cubit.state.audioEnabled, enabled);
        await cubit.setAspectRatio(AppAspectRatioMode.cover);
        final restored = SettingsCubit(SettingsService());
        await restored.initialize();
        expect(restored.state.audioEnabled, enabled);
        expect(restored.state.cameraFilter, 'Entrance');
        expect(restored.state.aspectRatio, AppAspectRatioMode.cover);
        await restored.close();
      }
    },
  );

  test('camera view defaults to list and persists every selection', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final cubit = SettingsCubit(SettingsService());
    await cubit.initialize();
    addTearDown(cubit.close);
    expect(cubit.state.cameraViewMode, CameraViewMode.list);
    await cubit.setCameraFilter('Entrance');
    await cubit.setThemeMode(ThemeMode.dark);
    await cubit.setLanguageOverride('it');
    await cubit.setAspectRatio(AppAspectRatioMode.cover);

    final changes = <CameraViewMode>[];
    final subscription = cubit.stream.listen(
      (settings) => changes.add(settings.cameraViewMode),
    );
    addTearDown(subscription.cancel);
    for (final mode in [
      CameraViewMode.smallTiles,
      CameraViewMode.mediumTiles,
      CameraViewMode.largeTiles,
      CameraViewMode.list,
    ]) {
      await cubit.setCameraViewMode(mode);
      final restored = await SettingsService().load();
      expect(restored.cameraViewMode, mode);
      expect(restored.cameraFilter, 'Entrance');
      expect(restored.themeMode, ThemeMode.dark);
      expect(restored.languageCode, 'it');
      expect(restored.aspectRatio, AppAspectRatioMode.cover);
    }
    expect(changes, [
      CameraViewMode.smallTiles,
      CameraViewMode.mediumTiles,
      CameraViewMode.largeTiles,
      CameraViewMode.list,
    ]);
  });

  test(
    'theme defaults to system and persists without changing other settings',
    () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final service = SettingsService();
      final cubit = SettingsCubit(service);
      await cubit.initialize();
      expect(cubit.state.themeMode, ThemeMode.system);
      await cubit.setCameraFilter('Entrance');
      await cubit.setLanguageOverride('it');
      await cubit.setAspectRatio(AppAspectRatioMode.cover);

      for (final mode in [ThemeMode.dark, ThemeMode.light, ThemeMode.system]) {
        await cubit.setThemeMode(mode);
        expect(cubit.state.themeMode, mode);
        final restored = SettingsCubit(SettingsService());
        await restored.initialize();
        expect(restored.state.themeMode, mode);
        expect(restored.state.cameraFilter, 'Entrance');
        expect(restored.state.languageCode, 'it');
        expect(restored.state.aspectRatio, AppAspectRatioMode.cover);
        await restored.close();
      }
      await cubit.close();
    },
  );

  test('camera filter persists across launches and can be cleared', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final service = SettingsService();
    final cubit = SettingsCubit(service);
    await cubit.initialize();
    expect(cubit.state.cameraFilter, isEmpty);

    await Future.wait(<Future<void>>[
      cubit.setCameraFilter('E'),
      cubit.setCameraFilter('En'),
      cubit.setCameraFilter('Entrance'),
    ]);
    await cubit.setLanguageOverride('it');
    await cubit.setAspectRatio(AppAspectRatioMode.cover);
    await cubit.close();

    final restored = SettingsCubit(SettingsService());
    await restored.initialize();
    expect(restored.state.cameraFilter, 'Entrance');
    expect(restored.state.languageCode, 'it');
    expect(restored.state.aspectRatio, AppAspectRatioMode.cover);

    await restored.setCameraFilter('');
    expect((await SettingsService().load()).cameraFilter, isEmpty);
    await restored.close();
  });

  test('copyWith clears language code when returning to system mode', () {
    var settings = const AppSettings(
      aspectRatio: AppAspectRatioMode.cover,
      languageMode: LanguageMode.overrideApp,
      languageCode: 'it',
    );
    expect(
      settings.copyWith(aspectRatio: AppAspectRatioMode.stretch).aspectRatio,
      AppAspectRatioMode.stretch,
    );
    settings = settings.copyWith(
      languageMode: LanguageMode.system,
      clearLanguageCode: true,
    );
    expect(settings.languageCode, isNull);
  });

  test(
    'system locale follows the device, override is applied immediately',
    () async {
      final service = FakeSettingsService(const AppSettings());
      final cubit = SettingsCubit(service, deviceLocale: 'it_IT');
      await cubit.initialize();
      expect(cubit.locale, const Locale('it'));

      await cubit.setLanguageOverride('fr');
      expect(cubit.state.languageCode, 'fr');
      expect(cubit.locale, const Locale('fr'));
      expect(service.saved?.languageCode, 'fr');

      await cubit.setSystemLanguage();
      expect(cubit.locale, const Locale('it'));
      expect(service.saved?.languageCode, isNull);

      await cubit.setAspectRatio(AppAspectRatioMode.cover);
      expect(cubit.state.aspectRatio, AppAspectRatioMode.cover);

      await cubit.close();
    },
  );

  test('unsupported device locales fall back to English', () async {
    final cubit = SettingsCubit(
      FakeSettingsService(const AppSettings()),
      deviceLocale: 'de_DE',
    );
    await cubit.initialize();
    expect(cubit.locale, const Locale('en'));
    await cubit.close();
  });
}
