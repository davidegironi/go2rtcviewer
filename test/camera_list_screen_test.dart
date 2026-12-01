import 'dart:io';

import 'package:flutter/rendering.dart' show RenderParagraph;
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
import 'package:go2rtcviewer/widgets/account_camera_group.dart';
import 'package:go2rtcviewer/widgets/camera_snapshot.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image/image.dart' as img;

import 'cubits_test.dart'
    show FakeAccountService, Fakego2rtc, FakeSnapshotService, account;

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
    'tiles adapt to width and size, open cameras and disable offline',
    (tester) async {
      const cameraItems = [
        Camera(
          name:
              'Entrance with a very long camera name that must be truncated '
              'without increasing the tile height',
          accountId: 'a',
        ),
        Camera(name: 'Kitchen', accountId: 'a'),
        Camera(name: 'Garage', accountId: 'a'),
        Camera(name: 'Garden', accountId: 'a'),
      ];
      int? opened;
      Future<void> show(
        CameraViewMode mode, {
        double width = 780,
        bool connected = true,
        double textScale = 1,
      }) async {
        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: SingleChildScrollView(
                child: Align(
                  alignment: Alignment.topLeft,
                  child: SizedBox(
                    width: width,
                    child: MediaQuery(
                      data: MediaQueryData(
                        textScaler: TextScaler.linear(textScale),
                      ),
                      child: AccountCameraGroup(
                        account: account('a'),
                        state: CamerasState(
                          statuses: {
                            'a': CameraLoadStatus(
                              connected
                                  ? AppAccountStatus.ok
                                  : AppAccountStatus.noConnection,
                            ),
                          },
                        ),
                        cameras: cameraItems,
                        snapshots: SnapshotService(),
                        viewMode: mode,
                        onOpen: (index) => opened = index,
                        onRetry: () {},
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
      }

      void expectSingleLineTiles() {
        final first = find.byType(CameraListItem).at(0);
        final second = find.byType(CameraListItem).at(1);
        expect(tester.getSize(first).height, tester.getSize(second).height);
        final title = find.text(cameraItems.first.name);
        expect(tester.widget<Text>(title).maxLines, 1);
        expect(tester.widget<Text>(title).overflow, TextOverflow.ellipsis);
        expect(
          tester.renderObject<RenderParagraph>(title).didExceedMaxLines,
          isTrue,
        );
      }

      final widths = <double>[];
      for (final mode in [
        CameraViewMode.smallTiles,
        CameraViewMode.mediumTiles,
        CameraViewMode.largeTiles,
      ]) {
        await show(mode);
        expectSingleLineTiles();
        final first = find.byType(CameraListItem).at(0);
        final second = find.byType(CameraListItem).at(1);
        widths.add(tester.getSize(first).width);
        expect(tester.getTopLeft(first).dy, tester.getTopLeft(second).dy);
        expect(
          tester.getTopLeft(second).dx,
          greaterThan(tester.getTopLeft(first).dx),
        );
        final preview = find.descendant(
          of: first,
          matching: find.byType(CameraSnapshot),
        );
        final size = tester.getSize(preview);
        expect(size.width / size.height, closeTo(16 / 9, 0.001));
        await tester.tap(find.text('Kitchen'));
        expect(opened, 1);
        expect(tester.takeException(), isNull);
      }
      expect(widths[0], lessThan(widths[1]));
      expect(widths[1], lessThan(widths[2]));

      await show(CameraViewMode.smallTiles, width: 340);
      expect(
        tester.getTopLeft(find.byType(CameraListItem).at(0)).dy,
        tester.getTopLeft(find.byType(CameraListItem).at(1)).dy,
      );
      await show(CameraViewMode.largeTiles, width: 340, textScale: 2);
      expectSingleLineTiles();
      expect(
        tester.getTopLeft(find.byType(CameraListItem).at(1)).dy,
        greaterThan(tester.getTopLeft(find.byType(CameraListItem).at(0)).dy),
      );
      expect(tester.takeException(), isNull);

      opened = null;
      await show(CameraViewMode.smallTiles, connected: false);
      await tester.tap(find.text('Kitchen'));
      expect(opened, isNull);
      expect(tester.takeException(), isNull);
    },
  );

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
      final go2rtc = Fakego2rtc()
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

      await settings.setCameraViewMode(CameraViewMode.smallTiles);
      await tester.pumpAndSettle();
      expect(
        tester.widget<CameraListItem>(find.byType(CameraListItem).first).tile,
        isTrue,
      );
      expect(find.text('Kitchen'), findsNothing);
      await tester.tap(find.byType(TextField));
      await tester.pump();
      expect(
        tester
            .widget<EditableText>(find.byType(EditableText))
            .focusNode
            .hasFocus,
        isTrue,
      );
      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<EditableText>(find.byType(EditableText))
            .focusNode
            .hasFocus,
        isFalse,
      );
      await tester.tapAt(const Offset(10, 300));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(TextField));
      await tester.pump();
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
      expect(
        tester
            .widget<EditableText>(find.byType(EditableText))
            .focusNode
            .hasFocus,
        isFalse,
      );
      expect(go2rtc.requests, ['a', 'b']);
      expect(find.byType(Image), findsOneWidget);
      expect(tester.widget<Image>(find.byType(Image)).fit, BoxFit.contain);
      await settings.setCameraViewMode(CameraViewMode.list);
      await tester.pumpAndSettle();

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
