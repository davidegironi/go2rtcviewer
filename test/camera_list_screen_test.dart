import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go2rtcviewer/l10n/generated/app_localizations.dart';
import 'package:go2rtcviewer/models/app_settings.dart';
import 'package:go2rtcviewer/screens/camera_list_screen.dart';
import 'package:go2rtcviewer/screens/camera_view_screen.dart';
import 'package:go2rtcviewer/services/settings_service.dart';
import 'package:go2rtcviewer/services/snapshot_service.dart';
import 'package:go2rtcviewer/services/webrtc_service.dart';
import 'package:go2rtcviewer/models/camera.dart';
import 'package:go2rtcviewer/state/cameras/cameras_cubit.dart';
import 'package:go2rtcviewer/state/settings/settings_cubit.dart';
import 'package:go2rtcviewer/state/viewer/viewer_cubit.dart';
import 'package:go2rtcviewer/utils/dio_utils.dart';
import 'package:go2rtcviewer/utils/constants.dart';
import 'package:go2rtcviewer/widgets/camera_list_item.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image/image.dart' as img;

import 'cubits_test.dart'
    show FakeAccountService, FakeGo2RTC, FakeSnapshotService, account;

class TestViewerCubit extends ViewerCubit {
  TestViewerCubit({
    required super.webrtc,
    required super.accounts,
    required super.snapshots,
    required super.settings,
  });

  void simulatePlaying() =>
      emit(state.copyWith(status: ViewerStatus.playing, total: 1));
}

void main() {
  testWidgets(
    'dashboard restores and applies the filter across servers and opens matches',
    (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final service = SettingsService();
      await service.save(const AppSettings(cameraFilter: 'TRaN'));
      final settings = SettingsCubit(service);
      final snapshotRoot = (await tester.runAsync(
        () => Directory.systemTemp.createTemp('go2rtcviewer-dashboard-test-'),
      ))!;
      addTearDown(() => snapshotRoot.delete(recursive: true));
      final snapshots = FakeSnapshotService(root: snapshotRoot);
      final accounts = FakeAccountService(
        initial: [account('a'), account('b')],
      );
      final go2rtc = FakeGo2RTC()
        ..results['a'] = const DioUtilsResponse<List<String>>(
          response: ['Kitchen', 'Side Entrance'],
        )
        ..results['b'] = const DioUtilsResponse<List<String>>(
          response: ['Entrance rear', 'Garage'],
        );
      final cameras = CamerasCubit(
        accounts: accounts,
        go2rtc: go2rtc,
        snapshots: snapshots,
      );
      final viewer = TestViewerCubit(
        webrtc: WebRTCService(go2rtc: go2rtc, snapshots: snapshots),
        accounts: accounts,
        snapshots: snapshots,
        settings: settings,
      );
      GetIt.instance.registerSingleton<SnapshotService>(snapshots);
      addTearDown(() async {
        await viewer.close();
        await cameras.close();
        await settings.close();
        await GetIt.instance.unregister<SnapshotService>();
      });

      CameraViewArguments? opened;
      final navigator = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<SettingsCubit>.value(value: settings),
            BlocProvider<CamerasCubit>.value(value: cameras),
            BlocProvider<ViewerCubit>.value(value: viewer),
          ],
          child: MaterialApp(
            navigatorKey: navigator,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('en'),
            home: const CameraListScreen(),
            onGenerateRoute: (route) {
              opened = route.arguments! as CameraViewArguments;
              return MaterialPageRoute<void>(
                builder: (_) => const Scaffold(body: Text('Camera opened')),
              );
            },
          ),
        ),
      );
      await settings.initialize();
      await tester.pumpAndSettle();

      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        'TRaN',
      );
      expect(find.text('Side Entrance'), findsOneWidget);
      expect(find.text('Entrance rear'), findsOneWidget);
      expect(find.text('Kitchen'), findsNothing);
      expect(find.text('Garage'), findsNothing);
      expect(find.text('user'), findsNothing);
      expect(find.text('http://a.local:1984'), findsOneWidget);
      expect(find.text('Connected'), findsNWidgets(2));
      expect(find.byIcon(Icons.no_photography_outlined), findsNWidgets(2));
      expect(find.text('No snapshot yet'), findsNothing);
      expect(
        tester.getTopLeft(find.byType(TextField)).dy,
        lessThan(tester.getTopLeft(find.text('http://a.local:1984')).dy),
      );

      await tester.tap(find.text('Side Entrance'));
      await tester.pumpAndSettle();
      expect(opened!.index, 0);
      expect(opened!.cameras.map((camera) => camera.name), ['Side Entrance']);
      viewer.simulatePlaying();
      await tester.pump();
      final snapshot = snapshots.fileFor('a', 'Side Entrance');
      await tester.runAsync(() async {
        await snapshot.parent.create(recursive: true);
        await snapshot.writeAsBytes(
          img.encodeJpg(img.Image(width: 4, height: 4)),
        );
      });
      navigator.currentState!.pop();
      await viewer.leave();
      await tester.pumpAndSettle();
      expect(go2rtc.requests, ['a', 'b']);
      expect(find.byType(Image), findsOneWidget);

      go2rtc.results['a'] = const DioUtilsResponse(
        error: AppErrorCode.noInternet,
      );
      await tester.drag(find.byType(ListView), const Offset(0, 350));
      await tester.pumpAndSettle();
      expect(go2rtc.requests, ['a', 'b', 'a', 'b']);
      expect(find.text('Side Entrance'), findsOneWidget);
      final offline = tester.widget<CameraListItem>(
        find.byWidgetPredicate(
          (widget) =>
              widget is CameraListItem &&
              widget.camera ==
                  const Camera(name: 'Side Entrance', accountId: 'a'),
        ),
      );
      expect(offline.onTap, isNull);
      await tester.tap(find.text('Side Entrance'));
      await tester.pumpAndSettle();
      expect(find.text('Camera opened'), findsNothing);

      go2rtc.results['a'] = const DioUtilsResponse(
        response: ['Kitchen', 'Side Entrance'],
      );
      await tester.tap(find.byIcon(Icons.refresh));
      await tester.pumpAndSettle();
      expect(find.text('Connected'), findsNWidgets(2));
      expect(
        tester
            .widget<CameraListItem>(
              find.byWidgetPredicate(
                (widget) =>
                    widget is CameraListItem &&
                    widget.camera.name == 'Side Entrance',
              ),
            )
            .onTap,
        isNotNull,
      );

      await tester.enterText(find.byType(TextField), 'missing');
      await tester.pumpAndSettle();
      expect(find.text('No cameras match the filter'), findsNWidgets(2));
      expect(find.text('Side Entrance'), findsNothing);

      await tester.enterText(find.byType(TextField), '');
      await tester.pumpAndSettle();
      expect(find.text('Kitchen'), findsOneWidget);
      expect(find.text('Side Entrance'), findsOneWidget);
      expect((await service.load()).cameraFilter, isEmpty);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
