import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go2rtcviewer/l10n/generated/app_localizations.dart';
import 'package:go2rtcviewer/models/app_settings.dart';
import 'package:go2rtcviewer/models/camera.dart';
import 'package:go2rtcviewer/models/server_account.dart';
import 'package:go2rtcviewer/screens/camera_view_screen.dart';
import 'package:go2rtcviewer/services/settings_service.dart';
import 'package:go2rtcviewer/services/webrtc_service.dart';
import 'package:go2rtcviewer/state/settings/settings_cubit.dart';
import 'package:go2rtcviewer/state/viewer/viewer_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'cubits_test.dart'
    show FakeAccountService, FakeGo2RTC, FakeSnapshotService, account;

class AudioWebRTCService extends WebRTCService {
  AudioWebRTCService()
    : super(go2rtc: FakeGo2RTC(), snapshots: FakeSnapshotService());

  bool enabled = true;
  bool connected = false;
  final List<bool> enabledOnConnect = [];

  @override
  bool get isConnected => connected;

  @override
  void setAudioEnabled(bool enabled) => this.enabled = enabled;

  @override
  Future<void> connect(ServerAccount account, String streamName) async {
    await stop();
    connected = true;
    enabledOnConnect.add(enabled);
    onAudioAvailableChanged?.call(streamName != 'silent');
  }

  @override
  Future<void> capture(ServerAccount account, String streamName) async {}

  @override
  Future<void> stop() async {
    connected = false;
    onAudioAvailableChanged?.call(false);
  }
}

class FailingAudioSettingsService extends SettingsService {
  bool fail = false;

  @override
  Future<void> save(AppSettings settings) async {
    if (fail) throw StateError('Storage unavailable');
    await super.save(settings);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const cameras = [
    Camera(name: 'audio', accountId: 'a'),
    Camera(name: 'silent', accountId: 'a'),
    Camera(name: 'other audio', accountId: 'a'),
  ];

  late SettingsCubit settings;
  late AudioWebRTCService webrtc;
  late ViewerCubit viewer;

  void createViewer(SettingsService service) {
    settings = SettingsCubit(service);
    webrtc = AudioWebRTCService();
    viewer = ViewerCubit(
      webrtc: webrtc,
      accounts: FakeAccountService(initial: [account('a')]),
      snapshots: FakeSnapshotService(),
      settings: settings,
    );
    addTearDown(() async {
      await viewer.close();
      await settings.close();
    });
  }

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('mute is shared across cameras, silent streams, and reopen', () async {
    createViewer(SettingsService());
    await viewer.open(cameras, 0);
    expect(viewer.state.hasAudio, isTrue);
    await viewer.toggleAudio();
    expect(webrtc.enabled, isFalse);
    expect(viewer.state.audioEnabled, isFalse);

    await viewer.next();
    expect(viewer.state.hasAudio, isFalse);
    await viewer.toggleAudio();
    expect(settings.state.audioEnabled, isFalse);
    await viewer.next();
    expect(viewer.state.hasAudio, isTrue);
    expect(webrtc.enabledOnConnect, [true, false, false]);

    await viewer.leave();
    expect(webrtc.connected, isFalse);
    expect(viewer.state.hasAudio, isFalse);
    await viewer.open(cameras, 0);
    expect(webrtc.enabledOnConnect.last, isFalse);
    await viewer.toggleAudio();
    expect(webrtc.enabled, isTrue);
    expect((await SettingsService().load()).audioEnabled, isTrue);
  });

  testWidgets('speaker button reflects availability, mute, and save failure', (
    tester,
  ) async {
    final service = FailingAudioSettingsService();
    createViewer(service);
    await tester.pumpWidget(
      BlocProvider.value(
        value: viewer,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: const CameraViewScreen(
            args: CameraViewArguments(cameras: cameras, index: 0),
          ),
        ),
      ),
    );
    expect(
      tester.widget<IconButton>(find.byType(IconButton)).onPressed,
      isNull,
    );
    expect(find.byTooltip('No compatible audio available'), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.volume_up), findsOneWidget);
    await tester.tap(find.byTooltip('Mute audio'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.volume_mute), findsOneWidget);
    expect(webrtc.enabled, isFalse);

    service.fail = true;
    await tester.tap(find.byTooltip('Enable audio'));
    await tester.pumpAndSettle();
    expect(
      find.text('Could not save the audio preference. Please try again.'),
      findsOneWidget,
    );
    expect(settings.state.audioEnabled, isFalse);
    expect(webrtc.enabled, isFalse);

    await viewer.next();
    await tester.pumpAndSettle();
    expect(find.byTooltip('No compatible audio available'), findsOneWidget);
    expect(
      tester.widget<IconButton>(find.byType(IconButton)).onPressed,
      isNull,
    );
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
