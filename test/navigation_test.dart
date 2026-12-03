import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go2rtcviewer/l10n/generated/app_localizations.dart';
import 'package:go2rtcviewer/main/app_route.dart';
import 'package:go2rtcviewer/screens/about_screen.dart';
import 'package:go2rtcviewer/screens/camera_list_screen.dart';
import 'package:go2rtcviewer/screens/camera_view_screen.dart';
import 'package:go2rtcviewer/screens/accounts_screen.dart';
import 'package:go2rtcviewer/screens/login_screen.dart';
import 'package:go2rtcviewer/screens/splash_screen.dart';
import 'package:go2rtcviewer/services/account_service.dart';
import 'package:go2rtcviewer/services/auth_service.dart';
import 'package:go2rtcviewer/services/settings_service.dart';
import 'package:go2rtcviewer/services/snapshot_service.dart';
import 'package:go2rtcviewer/services/storage_service.dart';
import 'package:go2rtcviewer/services/webrtc_service.dart';
import 'package:go2rtcviewer/state/cameras/cameras_cubit.dart';
import 'package:go2rtcviewer/state/session/session_cubit.dart';
import 'package:go2rtcviewer/state/settings/settings_cubit.dart';
import 'package:go2rtcviewer/state/viewer/viewer_cubit.dart';
import 'package:go2rtcviewer/utils/constants.dart';
import 'package:go2rtcviewer/utils/dio_utils.dart';
import 'package:go2rtcviewer/utils/helpers.dart';
import 'package:go2rtcviewer/widgets/app_drawer.dart';
import 'package:go2rtcviewer/widgets/app_logo.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'cubits_test.dart'
    show FakeAccountService, Fakego2rtc, FakeSnapshotService, account;

const _testPackageVersion = 'test-version';

class _PendingSnapshotService extends FakeSnapshotService {
  final initialized = Completer<void>();
  bool started = false;

  @override
  Future<void> init() {
    started = true;
    return initialized.future;
  }
}

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('branding renders in $brightness without delaying startup', (
      tester,
    ) async {
      PackageInfo.setMockInitialValues(
        appName: 'go2rtcviewer',
        packageName: 'go2rtcviewer',
        version: _testPackageVersion,
        buildNumber: '2',
        buildSignature: '',
      );
      final snapshots = _PendingSnapshotService();
      final session = SessionCubit(
        accounts: FakeAccountService(),
        snapshots: snapshots,
      );
      addTearDown(session.close);

      Widget app(Widget home) => MaterialApp(
        theme: ThemeData(brightness: brightness),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: home,
      );

      void expectLogo() {
        expect(find.byType(AppLogo), findsOneWidget);
        final image = tester.widget<Image>(
          find.descendant(
            of: find.byType(AppLogo),
            matching: find.byType(Image),
          ),
        );
        expect(
          (image.image as AssetImage).assetName,
          'tools/icons/generated/icon.png',
        );
        expect(tester.takeException(), isNull);
      }

      await tester.pumpWidget(
        app(BlocProvider.value(value: session, child: const SplashScreen())),
      );
      expect(snapshots.started, isTrue);
      expect(session.state.status, SessionStatus.splash);
      expectLogo();
      snapshots.initialized.complete();
      await tester.pump();
      expect(session.state.status, SessionStatus.login);

      await tester.pumpWidget(app(const Scaffold(body: AppDrawer())));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(AppDrawer),
          matching: find.text('Settings'),
        ),
        findsNWidgets(2),
      );
      expect(find.byType(AppLogo), findsNothing);
      expect(find.byType(ListTile), findsNWidgets(3));

      await tester.pumpWidget(app(const AboutScreen()));
      await tester.pumpAndSettle();
      expectLogo();
      expect(find.text('Version $_testPackageVersion'), findsOneWidget);
      expect(
        tester.getBottomLeft(find.byType(AppLogo)).dy,
        lessThan(tester.getTopLeft(find.text('go2rtc Viewer')).dy),
      );
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }

  testWidgets('failed additions stay editable and duplicate successes return', (
    tester,
  ) async {
    FlutterSecureStorage.setMockInitialValues({});
    final snapshots = FakeSnapshotService();
    final go2rtc = Fakego2rtc();
    final accounts = AccountService(
      storage: StorageService(),
      auth: AuthService(go2rtcService: go2rtc),
      snapshots: snapshots,
    );
    await accounts.add(account('a'));
    final session = SessionCubit(accounts: accounts, snapshots: snapshots);
    await session.initialize();
    final cameras = CamerasCubit(
      accounts: accounts,
      go2rtc: go2rtc,
      snapshots: snapshots,
    );
    addTearDown(() async {
      await cameras.close();
      await session.close();
    });
    final navigator = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider.value(value: session),
          BlocProvider.value(value: cameras),
        ],
        child: MaterialApp(
          navigatorKey: navigator,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(),
          onGenerateRoute: AppRoute.generateRoute,
        ),
      ),
    );
    navigator.currentState!.pushNamed(AppRoutes.accounts);
    await tester.pumpAndSettle();

    Future<void> fillAccount() async {
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      final inputs = find.byType(TextFormField);
      await tester.enterText(inputs.at(0), 'http://new.local:1984');
      await tester.enterText(inputs.at(1), 'user');
      await tester.enterText(inputs.at(2), 'password');
    }

    final id = Helpers.makeAccountId('http://new.local:1984', 'user');
    go2rtc.results[id] = const DioUtilsResponse(
      error: AppErrorCode.notLoggedIn,
    );
    await fillAccount();
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(session.state.status, SessionStatus.ready);
    expect(session.state.accounts, hasLength(1));
    expect(find.text('http://new.local:1984'), findsOneWidget);

    go2rtc.results[id] = const DioUtilsResponse(response: <String>[]);
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsNothing);
    expect(find.byType(AccountsScreen), findsOneWidget);
    expect(session.state.accounts, hasLength(2));

    await fillAccount();
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsNothing);
    expect(accounts.accounts, hasLength(2));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('only the dashboard has a menu and secondary screens go back', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    PackageInfo.setMockInitialValues(
      appName: 'go2rtcviewer',
      packageName: 'go2rtcviewer',
      version: _testPackageVersion,
      buildNumber: '2',
      buildSignature: '',
    );
    final accounts = FakeAccountService();
    final snapshots = FakeSnapshotService();
    final go2rtc = Fakego2rtc();
    final settings = SettingsCubit(SettingsService());
    final session = SessionCubit(accounts: accounts, snapshots: snapshots);
    final cameras = CamerasCubit(
      accounts: accounts,
      go2rtc: go2rtc,
      snapshots: snapshots,
    );
    final viewer = ViewerCubit(
      webrtc: WebRTCService(go2rtc: go2rtc, snapshots: snapshots),
      accounts: accounts,
      snapshots: snapshots,
      settings: settings,
    );
    GetIt.instance.registerSingleton<SnapshotService>(snapshots);
    addTearDown(() async {
      await viewer.close();
      await cameras.close();
      await session.close();
      await settings.close();
      await GetIt.instance.unregister<SnapshotService>();
    });

    final navigator = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider.value(value: settings),
          BlocProvider.value(value: session),
          BlocProvider.value(value: cameras),
          BlocProvider.value(value: viewer),
        ],
        child: MaterialApp(
          navigatorKey: navigator,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: const CameraListScreen(),
          onGenerateRoute: AppRoute.generateRoute,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text('go2rtc Viewer'),
      ),
      findsOneWidget,
    );

    void expectSecondaryScreen() {
      expect(find.byType(MenuButton), findsNothing);
      expect(find.byIcon(Icons.menu), findsNothing);
      expect(find.byType(AppDrawer), findsNothing);
      expect(tester.widget<Scaffold>(find.byType(Scaffold)).endDrawer, isNull);
      expect(find.byType(BackButton), findsOneWidget);
    }

    for (final label in ['Accounts', 'Settings', 'About']) {
      expect(find.byType(MenuButton), findsOneWidget);
      await tester.tap(find.byType(MenuButton));
      await tester.pumpAndSettle();
      final drawer = find.byType(AppDrawer);
      expect(
        find.descendant(of: drawer, matching: find.byType(ListTile)),
        findsNWidgets(3),
      );
      await tester.tap(
        find.descendant(
          of: find.byType(ListTile),
          matching: find.text(label),
        ),
      );
      await tester.pumpAndSettle();
      expectSecondaryScreen();
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.byType(CameraListScreen), findsOneWidget);
    }

    navigator.currentState!.pushNamed(
      AppRoutes.cameraView,
      arguments: const CameraViewArguments(cameras: [], index: 0),
    );
    await tester.pumpAndSettle();
    expectSecondaryScreen();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(MenuButton), findsOneWidget);
    expect(viewer.state.status, ViewerStatus.initial);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
