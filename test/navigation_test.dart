import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go2rtcviewer/l10n/generated/app_localizations.dart';
import 'package:go2rtcviewer/main/app_route.dart';
import 'package:go2rtcviewer/screens/camera_list_screen.dart';
import 'package:go2rtcviewer/screens/camera_view_screen.dart';
import 'package:go2rtcviewer/services/settings_service.dart';
import 'package:go2rtcviewer/services/snapshot_service.dart';
import 'package:go2rtcviewer/services/webrtc_service.dart';
import 'package:go2rtcviewer/state/cameras/cameras_cubit.dart';
import 'package:go2rtcviewer/state/session/session_cubit.dart';
import 'package:go2rtcviewer/state/settings/settings_cubit.dart';
import 'package:go2rtcviewer/state/viewer/viewer_cubit.dart';
import 'package:go2rtcviewer/utils/constants.dart';
import 'package:go2rtcviewer/widgets/app_drawer.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'cubits_test.dart'
    show FakeAccountService, FakeGo2RTC, FakeSnapshotService;

void main() {
  testWidgets('only the dashboard has a menu and secondary screens go back', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    PackageInfo.setMockInitialValues(
      appName: 'go2rtcviewer',
      packageName: 'go2rtcviewer',
      version: '0.2.0',
      buildNumber: '2',
      buildSignature: '',
    );
    final accounts = FakeAccountService();
    final snapshots = FakeSnapshotService();
    final go2rtc = FakeGo2RTC();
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
        matching: find.text('Go2RTC Viewer'),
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
      await tester.tap(find.descendant(of: drawer, matching: find.text(label)));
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
