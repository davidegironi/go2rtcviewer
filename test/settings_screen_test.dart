import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go2rtcviewer/l10n/generated/app_localizations.dart';
import 'package:go2rtcviewer/main/app.dart';
import 'package:go2rtcviewer/models/app_settings.dart';
import 'package:go2rtcviewer/screens/login_screen.dart';
import 'package:go2rtcviewer/screens/settings_screen.dart';
import 'package:go2rtcviewer/services/account_service.dart';
import 'package:go2rtcviewer/services/settings_service.dart';
import 'package:go2rtcviewer/services/snapshot_service.dart';
import 'package:go2rtcviewer/state/settings/settings_cubit.dart';
import 'package:go2rtcviewer/utils/constants.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'cubits_test.dart' show FakeAccountService, FakeSnapshotService;

void main() {
  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('login fields work in ${locale.languageCode}', (tester) async {
      SharedPreferences.setMockInitialValues({});
      GetIt.instance.registerSingleton<SettingsService>(SettingsService());
      GetIt.instance.registerSingleton<AccountService>(FakeAccountService());
      GetIt.instance.registerSingleton<SnapshotService>(FakeSnapshotService());
      addTearDown(() async {
        await GetIt.instance.unregister<SettingsService>();
        await GetIt.instance.unregister<AccountService>();
        await GetIt.instance.unregister<SnapshotService>();
      });
      final platform = tester.binding.platformDispatcher;
      platform.localeTestValue = locale;
      addTearDown(platform.clearLocaleTestValue);

      await tester.pumpWidget(const App());
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(TextFormField), findsNWidgets(3));
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'http://example.com');
      await tester.enterText(fields.at(1), 'user');
      await tester.enterText(fields.at(2), 'password');
      await tester.pump();
      expect(
        tester.widget<TextFormField>(fields.at(0)).controller!.text,
        'http://example.com',
      );
      expect(
        tester.widget<TextFormField>(fields.at(1)).controller!.text,
        'user',
      );
      expect(
        tester.widget<TextFormField>(fields.at(2)).controller!.text,
        'password',
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }

  testWidgets('app starts using the platform locale in system language mode', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    GetIt.instance.registerSingleton<SettingsService>(SettingsService());
    GetIt.instance.registerSingleton<AccountService>(FakeAccountService());
    GetIt.instance.registerSingleton<SnapshotService>(
      kIsWeb ? SnapshotService() : FakeSnapshotService(),
    );
    addTearDown(() async {
      await GetIt.instance.unregister<SettingsService>();
      await GetIt.instance.unregister<AccountService>();
      await GetIt.instance.unregister<SnapshotService>();
    });
    final platform = tester.binding.platformDispatcher;
    platform.localeTestValue = const Locale('en', 'GB');
    addTearDown(platform.clearLocaleTestValue);

    await tester.pumpWidget(const App());
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();

    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).locale,
      const Locale('en'),
    );
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('settings show current values and open choices only on tap', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final service = SettingsService();
    await service.save(
      const AppSettings(
        aspectRatio: AppAspectRatioMode.cover,
        languageMode: LanguageMode.overrideApp,
        languageCode: 'it',
      ),
    );
    final cubit = SettingsCubit(service);
    await cubit.initialize();
    addTearDown(cubit.close);
    await tester.pumpWidget(
      BlocProvider.value(
        value: cubit,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: const SettingsScreen(),
        ),
      ),
    );
    expect(find.text('Cover'), findsOneWidget);
    expect(find.text('Italiano'), findsOneWidget);
    expect(find.text('Stretch'), findsNothing);
    expect(find.text('System default'), findsOneWidget);

    for (final entry in {
      'Small tiles': CameraViewMode.smallTiles,
      'Medium tiles': CameraViewMode.mediumTiles,
      'Large tiles': CameraViewMode.largeTiles,
      'List': CameraViewMode.list,
    }.entries) {
      await tester.tap(find.text('Camera view'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(SimpleDialog),
          matching: find.text(entry.key),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(entry.key), findsOneWidget);
      expect((await service.load()).cameraViewMode, entry.value);
    }

    await tester.tap(find.text('Aspect ratio'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<ListTile>(find.widgetWithText(ListTile, 'Cover').last)
          .selected,
      isTrue,
    );
    await tester.tap(find.text('Stretch'));
    await tester.pumpAndSettle();
    expect(find.byType(SimpleDialog), findsNothing);
    expect(find.text('Stretch'), findsOneWidget);
    expect((await service.load()).aspectRatio, AppAspectRatioMode.stretch);

    await tester.tap(find.text('Language'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect((await service.load()).languageCode, 'en');

    await tester.tap(find.text('Language'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(SimpleDialog),
        matching: find.text('System default'),
      ),
    );
    await tester.pumpAndSettle();
    expect((await service.load()).languageMode, LanguageMode.system);
    expect(find.text('System default'), findsNWidgets(2));

    await tester.tap(find.text('Aspect ratio'));
    await tester.pumpAndSettle();
    Navigator.of(tester.element(find.byType(SimpleDialog))).pop();
    await tester.pumpAndSettle();
    expect(cubit.state.aspectRatio, AppAspectRatioMode.stretch);
    expect(tester.takeException(), isNull);
  });

  testWidgets('theme chooser updates the app and follows system brightness', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final service = SettingsService();
    await service.save(
      const AppSettings(
        languageMode: LanguageMode.overrideApp,
        languageCode: 'en',
      ),
    );
    GetIt.instance.registerSingleton<SettingsService>(service);
    GetIt.instance.registerSingleton<AccountService>(FakeAccountService());
    GetIt.instance.registerSingleton<SnapshotService>(FakeSnapshotService());
    addTearDown(() async {
      await GetIt.instance.unregister<SettingsService>();
      await GetIt.instance.unregister<AccountService>();
      await GetIt.instance.unregister<SnapshotService>();
    });
    final platform = tester.binding.platformDispatcher;
    platform.platformBrightnessTestValue = Brightness.dark;
    addTearDown(platform.clearPlatformBrightnessTestValue);

    await tester.pumpWidget(const App());
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
    tester
        .state<NavigatorState>(find.byType(Navigator))
        .pushNamed(SettingsScreen.routeName);
    await tester.pumpAndSettle();

    Brightness brightness() =>
        Theme.of(tester.element(find.byType(SettingsScreen))).brightness;
    Future<void> choose(String label) async {
      await tester.tap(find.text('Theme'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(SimpleDialog),
          matching: find.text(label),
        ),
      );
      await tester.pumpAndSettle();
    }

    expect(brightness(), Brightness.dark);
    platform.platformBrightnessTestValue = Brightness.light;
    await tester.pumpAndSettle();
    expect(brightness(), Brightness.light);

    await choose('Dark');
    expect(brightness(), Brightness.dark);
    expect((await service.load()).themeMode, ThemeMode.dark);
    expect(find.text('Dark'), findsOneWidget);
    await choose('Light');
    platform.platformBrightnessTestValue = Brightness.dark;
    await tester.pumpAndSettle();
    expect(brightness(), Brightness.light);
    expect((await service.load()).themeMode, ThemeMode.light);

    await choose('System default');
    expect(brightness(), Brightness.dark);
    expect((await service.load()).themeMode, ThemeMode.system);

    await tester.tap(find.text('Theme'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<ListTile>(
            find.descendant(
              of: find.byType(SimpleDialog),
              matching: find.widgetWithText(ListTile, 'System default'),
            ),
          )
          .selected,
      isTrue,
    );
    Navigator.of(tester.element(find.byType(SimpleDialog))).pop();
    await tester.pumpAndSettle();
    expect((await service.load()).themeMode, ThemeMode.system);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
