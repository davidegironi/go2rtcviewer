/// Root widget: dependency providers, Material 3 theme, localization and
/// session-driven screen switching (reference app style).
library;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/generated/app_localizations.dart';
import '../models/app_settings.dart';
import '../services/account_service.dart';
import '../services/go2rtc_service.dart';
import '../services/settings_service.dart';
import '../services/snapshot_service.dart';
import '../services/webrtc_service.dart';
import '../state/cameras/cameras_cubit.dart';
import '../state/session/session_cubit.dart';
import '../state/settings/settings_cubit.dart';
import '../state/viewer/viewer_cubit.dart';
import 'app_route.dart';
import 'app_themedata.dart';

class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: <BlocProvider<dynamic>>[
      BlocProvider<SettingsCubit>(
        create: (_) => SettingsCubit(
          GetIt.instance.get<SettingsService>(),
          deviceLocale: WidgetsBinding.instance.platformDispatcher.locale
              .toString(),
        ),
      ),
      BlocProvider<SessionCubit>(
        create: (_) => SessionCubit(
          accounts: GetIt.instance.get<AccountService>(),
          snapshots: GetIt.instance.get<SnapshotService>(),
        ),
      ),
      BlocProvider<CamerasCubit>(
        create: (_) => CamerasCubit(
          accounts: GetIt.instance.get<AccountService>(),
          go2rtc: GetIt.instance.get<Go2rtcService>(),
          snapshots: GetIt.instance.get<SnapshotService>(),
        ),
      ),
      BlocProvider<ViewerCubit>(
        create: (context) => ViewerCubit(
          webrtc: GetIt.instance.get<WebRTCService>(),
          accounts: GetIt.instance.get<AccountService>(),
          snapshots: GetIt.instance.get<SnapshotService>(),
          settings: context.read<SettingsCubit>(),
        ),
      ),
    ],
    child: const _AppView(),
  );
}

class _AppView extends StatefulWidget {
  const _AppView();

  @override
  State<_AppView> createState() => _AppViewState();
}

class _AppViewState extends State<_AppView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<SettingsCubit>().initialize();
    });
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<SettingsCubit, AppSettings>(
    builder: (context, settings) => MaterialApp(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      onGenerateRoute: AppRoute.generateRoute,
      theme: AppThemeData.theme(),
      darkTheme: AppThemeData.theme(brightness: Brightness.dark),
      themeMode: settings.themeMode,
      locale: context.read<SettingsCubit>().locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        ...AppLocalizations.localizationsDelegates,
        ...GlobalMaterialLocalizations.delegates,
      ],
      home: BlocBuilder<SessionCubit, SessionState>(
        builder: (context, state) => AppRoute.rootScreen(state),
      ),
    ),
  );
}
