/// Global settings: camera view, aspect ratio, language and theme selection.
library;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/generated/app_localizations.dart';
import '../models/app_settings.dart';
import '../state/settings/settings_cubit.dart';
import '../utils/constants.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const String routeName = '/settings';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: SafeArea(
        child: BlocBuilder<SettingsCubit, AppSettings>(
          builder: (context, settings) => ListView(
            padding: const EdgeInsets.symmetric(vertical: 8),
            children: <Widget>[
              ListTile(
                title: Text(l10n.cameraView),
                subtitle: Text(_cameraViewLabel(l10n, settings.cameraViewMode)),
                trailing: const Icon(Icons.chevron_right),
                onTap: () async {
                  final cubit = context.read<SettingsCubit>();
                  final value = await _choose(
                    context,
                    title: l10n.cameraView,
                    values: CameraViewMode.values,
                    selected: settings.cameraViewMode,
                    label: (mode) => _cameraViewLabel(l10n, mode),
                  );
                  if (value != null) await cubit.setCameraViewMode(value);
                },
              ),
              const Divider(),
              ListTile(
                title: Text(l10n.theme),
                subtitle: Text(_themeLabel(l10n, settings.themeMode)),
                trailing: const Icon(Icons.chevron_right),
                onTap: () async {
                  final cubit = context.read<SettingsCubit>();
                  final value = await _choose(
                    context,
                    title: l10n.theme,
                    values: const <ThemeMode>[
                      ThemeMode.system,
                      ThemeMode.dark,
                      ThemeMode.light,
                    ],
                    selected: settings.themeMode,
                    label: (mode) => _themeLabel(l10n, mode),
                  );
                  if (value != null) await cubit.setThemeMode(value);
                },
              ),
              const Divider(),
              ListTile(
                title: Text(l10n.aspectRatio),
                subtitle: Text(_aspectLabel(l10n, settings.aspectRatio)),
                trailing: const Icon(Icons.chevron_right),
                onTap: () async {
                  final cubit = context.read<SettingsCubit>();
                  final value = await _choose(
                    context,
                    title: l10n.aspectRatio,
                    values: AppAspectRatios.values,
                    selected: settings.aspectRatio,
                    label: (mode) => _aspectLabel(l10n, mode),
                  );
                  if (value != null) await cubit.setAspectRatio(value);
                },
              ),
              const Divider(),
              ListTile(
                title: Text(l10n.language),
                subtitle: Text(
                  settings.languageMode == LanguageMode.system
                      ? l10n.languageSystem
                      : _languageLabel(l10n, settings.languageCode),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () async {
                  final cubit = context.read<SettingsCubit>();
                  final value = await _choose(
                    context,
                    title: l10n.language,
                    values: <String>['system', ...AppLanguages.codes],
                    selected: settings.languageMode == LanguageMode.system
                        ? 'system'
                        : settings.languageCode,
                    label: (code) => code == 'system'
                        ? l10n.languageSystem
                        : _languageLabel(l10n, code),
                  );
                  if (value == 'system') {
                    await cubit.setSystemLanguage();
                  } else if (value != null) {
                    await cubit.setLanguageOverride(value);
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  static Future<T?> _choose<T>(
    BuildContext context, {
    required String title,
    required List<T> values,
    required T? selected,
    required String Function(T) label,
  }) => showDialog<T>(
    context: context,
    builder: (context) => SimpleDialog(
      title: Text(title),
      children: <Widget>[
        for (final value in values)
          ListTile(
            title: Text(label(value)),
            selected: value == selected,
            trailing: value == selected ? const Icon(Icons.check) : null,
            onTap: () => Navigator.of(context).pop(value),
          ),
      ],
    ),
  );

  static String _aspectLabel(AppLocalizations l10n, AppAspectRatioMode mode) =>
      switch (mode) {
        AppAspectRatioMode.keep => l10n.aspectKeep,
        AppAspectRatioMode.cover => l10n.aspectCover,
        AppAspectRatioMode.stretch => l10n.aspectStretch,
      };

  static String _cameraViewLabel(AppLocalizations l10n, CameraViewMode mode) =>
      switch (mode) {
        CameraViewMode.list => l10n.cameraViewList,
        CameraViewMode.smallTiles => l10n.cameraViewSmallTiles,
        CameraViewMode.mediumTiles => l10n.cameraViewMediumTiles,
        CameraViewMode.largeTiles => l10n.cameraViewLargeTiles,
      };

  static String _themeLabel(AppLocalizations l10n, ThemeMode mode) =>
      switch (mode) {
        ThemeMode.system => l10n.themeSystem,
        ThemeMode.dark => l10n.themeDark,
        ThemeMode.light => l10n.themeLight,
      };

  static String _languageLabel(AppLocalizations l10n, String? code) =>
      switch (code) {
        'it' => l10n.languageIt,
        'es' => l10n.languageEs,
        'fr' => l10n.languageFr,
        'ru' => l10n.languageRu,
        _ => l10n.languageEn,
      };
}
